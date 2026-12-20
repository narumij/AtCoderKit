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
