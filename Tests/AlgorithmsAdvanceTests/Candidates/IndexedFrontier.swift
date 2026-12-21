extension Sequence {
  /// 状態番号が initial.indices に収まる場合の合流。nil は未到達を表す。
  func frontierReductions<Value>(
    _ initial: [Value?],
    merging merge: @escaping (Value, Value) -> Value,
    _ step: @escaping (Int, Value, Element, (Int, Value) -> Void) -> Void
  ) -> some Sequence<[Value?]> {
    sequence(state: (first: true, input: makeIterator(), layer: initial)) { cursor in
      if cursor.first {
        cursor.first = false
        return cursor.layer
      }
      guard let element = cursor.input.next() else { return nil }
      var next = Array<Value?>(repeating: nil, count: cursor.layer.count)
      for i in cursor.layer.indices {
        guard let value = cursor.layer[i] else { continue }
        step(i, value, element) { j, proposal in
          if let old = next[j] { next[j] = merge(old, proposal) }
          else { next[j] = proposal }
        }
      }
      cursor.layer = next
      return next
    }
  }
}
