extension Sequence where Element: Sequence {

  /// 各行から 1 個ずつ取り出して列を作り、最短の行で止める。
  @inlinable
  public func transposed() -> [[Element.Element]] {
    let rows = map { $0.makeIterator() }
    guard !rows.isEmpty else { return [] }

    return Array(sequence(state: rows) { iterators in
      let column = iterators.indices.compactMap { iterators[$0].next() }
      return column.count == iterators.count ? column : nil
    })
  }
}
