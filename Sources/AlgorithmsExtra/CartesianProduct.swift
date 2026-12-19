extension Collection where Element: Collection {
  /// 各列から1個ずつ選ぶ。右端の列から先に進める。
  public func cartesianProduct() -> some Sequence<[Element.Element]> {
    let axes = Array(self)
    let starts = axes.map(\.startIndex)
    let empty = axes.contains(where: \.isEmpty)

    return sequence(state: (indices: starts, done: empty)) { state in
      guard !state.done else { return nil }
      let values = axes.indices.map { axes[$0][state.indices[$0]] }
      for i in axes.indices.reversed() {
        axes[i].formIndex(after: &state.indices[i])
        if state.indices[i] != axes[i].endIndex { return values }
        state.indices[i] = starts[i]
      }
      state.done = true
      return values
    }
  }
}
