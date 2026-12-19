/// 各列から1個ずつ選び、引数の順にタプルで返す。右端の列から先に進める。
@_disfavoredOverload
public func product<each C: Collection>(
  _ axes: repeat each C
) -> AnySequence<(repeat (each C).Element)> {
  var counts = [Int]()
  for axis in repeat each axes {
    counts.append(axis.count)
  }

  let initial = (offsets: Array(repeating: 0, count: counts.count), done: counts.contains(0))
  let rows = sequence(state: initial) { state -> (repeat (each C).Element)? in
    guard !state.done else { return nil }

    var i = 0
    func pick<A: Collection>(_ axis: A) -> A.Element {
      defer { i += 1 }
      return axis[axis.index(axis.startIndex, offsetBy: state.offsets[i])]
    }

    let row = (repeat pick(each axes))
    for j in counts.indices.reversed() {
      state.offsets[j] += 1
      if state.offsets[j] < counts[j] { return row }
      state.offsets[j] = 0
    }
    state.done = true
    return row
  }
  return AnySequence(rows)
}
