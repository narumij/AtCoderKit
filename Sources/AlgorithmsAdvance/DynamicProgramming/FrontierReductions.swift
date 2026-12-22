extension Collection {
  /// 各段で flatReduce の状態ごとの出現回数を集計する。先頭は遷移前の 1 件。
  /// 同じ段の同じ状態からは同じ候補が得られ、各状態の件数は Count に収まること。
  /// 過去の段に出現した状態も、今回の段で再び数える。
  public func frontierReductions<State: Hashable, Count: AdditiveArithmetic, Next: Sequence>(
    _ initial: State, unit: Count, _ step: @escaping (State, Element) -> Next
  ) -> some Sequence<[State: Count]> where Next.Element == State {
    // (astra) 初期値付き lazy.reductions の先読みで、停止した層の先を展開しないようにする。
    let start = (first: true, index: startIndex, layer: [initial: unit])
    return sequence(state: start) { cursor in
      if cursor.first {
        cursor.first = false
        return cursor.layer
      }
      guard cursor.index != endIndex else { return nil }
      let element = self[cursor.index]
      formIndex(after: &cursor.index)
      var next: [State: Count] = [:]
      for (state, ways) in cursor.layer {
        for child in step(state, element) {
          next[child, default: .zero] += ways
        }
      }
      cursor.layer = next
      return next
    }
  }
}
