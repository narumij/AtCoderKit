extension Sequence {
  /// 各段で同じ状態への寄与をまとめる。先頭は初期分布。辞書の走査順に依存しない結合則・交換則が必要。
  /// 合流前に各経路を展開した結果と一致させるには、遷移が合流演算を保つこと。
  func frontierReductions<State: Hashable, Value, Next: Sequence>(
    _ initial: [State: Value],
    merging merge: @escaping (Value, Value) -> Value,
    _ step: @escaping (State, Value, Element) -> Next
  ) -> some Sequence<[State: Value]> where Next.Element == (State, Value) {
    sequence(state: (first: true, input: makeIterator(), layer: initial)) { cursor in
      if cursor.first {
        cursor.first = false
        return cursor.layer
      }
      guard let element = cursor.input.next() else { return nil }
      var next: [State: Value] = [:]
      for (state, value) in cursor.layer {
        next.merge(step(state, value, element), uniquingKeysWith: merge)
      }
      cursor.layer = next
      return next
    }
  }
}
