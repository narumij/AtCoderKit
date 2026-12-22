import AlgorithmsExtra

private struct Optimum<Score> {
  let id: Int
  let score: Score
  let count: UInt
}

extension Collection where Index: Hashable {
  /// 各候補を (次の状態, 得点の増分) で返す。最適な経路のうち
  /// 0 始まりの順位にある経路を、各段の候補番号で返す。
  /// better は最大化なら >、最小化なら <。同点では元の候補順を保つ。
  ///
  /// 同じ位置と状態からは同じ遷移と増分が得られること。
  /// 得点の加算で大小や同点の関係が変わらず、途中の和も型に収まること。
  /// 到達する各状態の候補を一度調べ、最適な枝だけを復元用に残す。
  public func optimalChoices<State: Hashable, Score: AdditiveArithmetic, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    at rank: Int = 0,
    by better: (Score, Score) -> Bool,
    accepting accepts: (State) -> Bool = { _ in true }
  ) throws -> (score: Score, choices: [Int])? where Next.Element == (State, Score) {
    guard rank >= 0 else { return nil }
    guard let best = try rankedOptimalChoices(initial, step, through: rank, by: better, accepting: accepts),
      let choices = best.paths.unrank(rank)
    else { return nil }
    return (best.score, choices)
  }

  /// 最適値と、同点の候補番号列だけを元の順序でたどれる経路表を返す。該当なしなら nil。
  /// optimalChoices と同じ前提の下で全到達状態を調べ、得点の再計算なしで複数回検索できる。
  public func rankedOptimalChoices<State: Hashable, Score: AdditiveArithmetic, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    by better: (Score, Score) -> Bool,
    accepting accepts: (State) -> Bool = { _ in true }
  ) throws -> (score: Score, paths: CappedPaths<Int, Int>)? where Next.Element == (State, Score) {
    try rankedOptimalChoices(initial, step, through: Int.max, by: better, accepting: accepts)
  }

  internal func rankedOptimalChoices<State: Hashable, Score: AdditiveArithmetic, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    through rank: Int,
    by better: (Score, Score) -> Bool,
    accepting accepts: (State) -> Bool = { _ in true }
  ) throws -> (score: Score, paths: CappedPaths<Int, Int>)? where Next.Element == (State, Score) {
    let limit = UInt(rank) + 1
    typealias Position = SuffixPosition<Index, State>
    let start = Position(index: startIndex, state: initial)
    var table = ChoiceTable()
    let root: Optimum<Score>? = try memoizedDFS(start, expand: { position -> ([Score], [Position]) in
      guard position.index != endIndex else { return ([], []) }
      let next = index(after: position.index)
      var scores = [Score]()
      let children = step(position.state, self[position.index]).map { edge in
        let (child, gain) = edge
        scores.append(gain)
        return Position(index: next, state: child)
      }
      return (scores, children)
    }) { position, scores, children in
      if position.index == endIndex {
        guard accepts(position.state) else { return nil }
        return Optimum(id: ChoiceTable.terminal, score: .zero, count: 1)
      }
      var best: Score?
      var count: UInt = 0
      var winners: [CappedPaths<Int, Int>.Branch] = []
      for (i, result) in children.enumerated() {
        guard let child = result else { continue }
        let score = scores[i] + child.score
        if let previous = best {
          if better(previous, score) { continue }
          if better(score, previous) {
            winners.removeAll(keepingCapacity: true)
            count = 0
          }
        }
        best = score
        // (astra) 同点の枝は指定順位までで足りるが、後続により良い得点がないかは最後まで調べる。
        guard count < limit else { continue }
        winners.append((i, child.id, child.count))
        count += Swift.min(limit - count, child.count)
      }
      guard let best else { return nil }
      // (astra) 親の比較に使う得点は状態ごとに保持し、復元する番号列だけを共有する。
      return Optimum(id: table.register(winners), score: best, count: count)
    }
    guard let root else { return nil }
    return (root.score, table.paths(from: root.id))
  }
}
