private struct Position<Index: Hashable, State: Hashable>: Hashable {
  let index: Index
  let state: State
}

extension Collection where Index: Hashable {
  /// flatReduce の終状態を列挙順のまま集計する。結果が一つもなければ nil。
  /// 入力と各候補列は有限、結果件数は Int に収まること。
  /// 同じ位置・同じ状態からは常に同じ順の遷移と評価値が得られること。
  /// 全到達状態を先に調べるため、先頭数件だけ欲しい場合には向かない。
  func flatReduceBlocks<State: Hashable, Next: Sequence, Value>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    evaluating evaluate: (State) -> Value,
    identity: Value,
    combine: @escaping (Value, Value) -> Value
  ) throws -> RankedPathReductions<Int, Value>? where Next.Element == State {
    var blocks = ReductionBlocks(identity: identity, combine: combine)
    let start = Position(index: startIndex, state: initial)
    let root: Int? = try memoizedDFS(start) { position in
      guard position.index != endIndex else { return [] }
      let next = index(after: position.index)
      return step(position.state, self[position.index]).map { Position(index: next, state: $0) }
    } combine: { position, children in
      if position.index == endIndex { return blocks.leaf(evaluate(position.state)) }
      let ids = children.compactMap { $0 }
      guard !ids.isEmpty else { return nil }
      // 多分岐でも連結の深さが枝数に比例しないよう、中央で分ける。
      func join(_ range: Range<Int>) -> Int {
        if range.count == 1 { return ids[range.lowerBound] }
        let middle = range.lowerBound + range.count / 2
        let left = join(range.lowerBound..<middle)
        let right = join(middle..<range.upperBound)
        return blocks.concatenate(left, right)
      }
      return join(ids.indices)
    }
    return root.map { blocks.reductions(at: $0) }
  }
}

extension Collection where Index: Hashable {
  /// 条件に合う終状態のうち、順位 rank へ至る各段の候補番号を返す（いずれも 0 始まり）。
  /// 同じ状態に合流しても候補番号は区別する。候補の順と判定は毎回同じであること。
  /// 全到達状態を調べるが、解の総数は Int を超えてもよい。
  func flatReduceChoices<State: Hashable, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    at rank: Int,
    accepting accepts: (State) -> Bool
  ) throws -> [Int]? where Next.Element == State {
    guard rank >= 0 else { return nil }
    let limit = UInt(rank) + 1
    let start = Position(index: startIndex, state: initial)
    var edges: [[(key: Int, child: Int, count: UInt)]] = []
    let root: (id: Int, count: UInt) = try memoizedDFS(start) { position in
      guard position.index != endIndex else { return [] }
      let next = index(after: position.index)
      return step(position.state, self[position.index]).map { Position(index: next, state: $0) }
    } combine: { position, children in
      var count: UInt = position.index == endIndex && accepts(position.state) ? 1 : 0
      let id = edges.count
      edges.append(children.enumerated().map { i, child in
        count += Swift.min(limit - count, child.count)
        return (i, child.id, child.count)
      })
      return (id, count)
    }
    guard root.count == limit else { return nil }
    // 件数 0 の枝には降りないため、到達する葉は必ず条件を満たす。
    return CappedPaths<Int, Int>(
      root: root.id, endings: { edges[$0].isEmpty ? 1 : 0 },
      branches: { id, _ in edges[id] }
    ).unrank(rank)
  }
}
