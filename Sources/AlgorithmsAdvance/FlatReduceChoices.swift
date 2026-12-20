import AlgorithmsExtra

extension Collection where Index: Hashable {
  /// 条件に合う終状態のうち、順位 rank へ至る各段の候補番号を返す（いずれも 0 始まり）。
  /// 同じ状態に合流しても候補番号は区別する。候補の順と判定は毎回同じであること。
  /// 全到達状態を調べるが、解の総数は Int を超えてもよい。
  public func flatReduceChoices<State: Hashable, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    at rank: Int,
    accepting accepts: (State) -> Bool
  ) throws -> [Int]? where Next.Element == State {
    guard rank >= 0 else { return nil }
    let limit = UInt(rank) + 1
    var edges: [[CappedPaths<Int, Int>.Branch]] = []
    let root: (id: Int, count: UInt) = try foldSuffixes(initial, step, finish: { state in
      let id = edges.count
      edges.append([])
      return (id, accepts(state) ? 1 : 0)
    }) { children in
      let (count, outgoing) = children.enumerated().transduce(UInt.zero) { count, pair in
        let (i, child) = pair
        count += Swift.min(limit - count, child.count)
        return (i, child.id, child.count)
      }
      edges.append(outgoing)
      return (edges.count - 1, count)
    }
    guard root.count == limit else { return nil }
    // 件数 0 の枝には降りないため、到達する葉は必ず条件を満たす。
    return CappedPaths<Int, Int>(
      root: root.id, endings: { edges[$0].isEmpty ? 1 : 0 },
      branches: { id, _ in edges[id] }
    ).unrank(rank)
  }
}
