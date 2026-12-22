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
    return try rankedChoices(initial, step, through: rank, accepting: accepts)?.unrank(rank)
  }

  /// 条件を満たす候補番号列の順位と復元に使う経路表を一度作る。該当なしなら nil。
  /// 同じ入力位置・状態の続きは共有する。候補の順序と終端判定は固定すること。
  /// 到達状態数 V、候補総数 E に対して平均 O(V + E) 時間・領域（各操作が定数時間の場合）。
  public func rankedChoices<State: Hashable, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    accepting accepts: (State) -> Bool
  ) throws -> CappedPaths<Int, Int>? where Next.Element == State {
    try rankedChoices(initial, step, through: Int.max, accepting: accepts)
  }

  // (astra) 各段で残りの順位は増えない。指定順位までの解が揃えば、それ以降の枝は復元に使わない。
  internal func rankedChoices<State: Hashable, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    through rank: Int,
    accepting accepts: (State) -> Bool
  ) throws -> CappedPaths<Int, Int>? where Next.Element == State {
    let limit = UInt(rank) + 1
    var table = ChoiceTable()
    let root: (id: Int, count: UInt) = try foldSuffixes(initial, step, finish: { state in
      (ChoiceTable.terminal, accepts(state) ? 1 : 0)
    }) { children in
      // (astra) 候補番号は元の列で付けてから、解を持たない枝を除く。
      var outgoing: [ChoiceTable.Branch] = []
      var count: UInt = 0
      for (i, child) in children.enumerated() where child.count > 0 {
        outgoing.append((i, child.id, child.count))
        count += Swift.min(limit - count, child.count)
        if count == limit { break }
      }
      guard count > 0 else { return (ChoiceTable.terminal, 0) }
      return (table.register(outgoing), count)
    }
    guard root.count > 0 else { return nil }
    return table.paths(from: root.id)
  }
}
