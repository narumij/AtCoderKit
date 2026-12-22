extension Collection where Index: Hashable {
  /// flatReduce の終状態を列挙順のまま集計する。結果が一つもなければ nil。
  /// 入力と各候補列は有限、結果件数は Int に収まること。
  /// 同じ位置・同じ状態からは常に同じ順の遷移と評価値が得られること。
  /// 全到達状態を先に調べるため、先頭数件だけ欲しい場合には向かない。
  public func flatReduceBlocks<State: Hashable, Next: Sequence, Value>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    evaluating evaluate: (State) -> Value,
    identity: Value,
    combine: @escaping (Value, Value) -> Value
  ) throws -> RankedPathReductions<Int, Value>? where Next.Element == State {
    var blocks = ReductionBlocks(identity: identity, combine: combine)
    // (astra) 左右の列が同じ連結は一度だけ計算する。評価値の一致だけでは区間の中身は決まらない。
    var joined: [SIMD2<Int>: Int] = [:]
    let root: Int? = try foldSuffixes(initial, step, finish: { blocks.leaf(evaluate($0)) }) { children in
      if children.count == 1 { return children[0] }
      let ids = children.compactMap { $0 }
      guard !ids.isEmpty else { return nil }
      // (astra) 多分岐でも連結の深さが枝数に比例しないよう、中央で分ける。
      func join(_ range: Range<Int>) -> Int {
        if range.count == 1 { return ids[range.lowerBound] }
        let middle = range.lowerBound + range.count / 2
        let left = join(range.lowerBound..<middle)
        let right = join(middle..<range.upperBound)
        let pair = SIMD2(left, right)
        if let id = joined[pair] { return id }
        let id = blocks.concatenate(left, right)
        joined[pair] = id
        return id
      }
      return join(ids.indices)
    }
    return root.map { blocks.reductions(at: $0) }
  }
}
