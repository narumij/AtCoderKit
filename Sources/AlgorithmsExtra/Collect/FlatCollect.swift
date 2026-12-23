extension Sequence {
  /// Transforms each input once and returns all combinations of the resulting axes.
  ///
  /// The last axis varies fastest. An empty axis produces no rows. Empty input
  /// produces one empty row. Use `lazy.flatCollect` to defer row enumeration.
  ///
  /// - Parameter transform: Produces the choices for one input.
  /// - Complexity: O(n + n * r) time for n inputs and r rows, assuming
  ///   constant-time transforms and index operations. Stores all output rows.
  @inlinable
  public func flatCollect<Choices: Collection>(
    _ transform: @escaping (Element) -> Choices
  ) -> [[Choices.Element]] {
    map(transform)._sequenceA()
  }
}

extension LazySequenceProtocol {
  /// Lazily enumerates the Cartesian product, varying the last axis fastest.
  ///
  /// Before returning, transforms inputs up to and including the first empty
  /// axis, or all inputs if none is empty. An empty axis yields no rows.
  /// Empty input yields one empty row.
  ///
  ///     Array([1, 2].lazy.flatCollect { (x: Int) in [x, -x] })
  ///     // [[1, 2], [1, -2], [-1, 2], [-1, -2]]
  ///
  /// - Complexity: O(n) setup time for constant-time transformations and
  ///   O(n) time per row for n axes.
  @inlinable
  public func flatCollect<Choices: Collection>(
    _ transform: @escaping (Element) -> Choices
  ) -> some Sequence<[Choices.Element]> & LazySequenceProtocol {
    map(transform)._sequenceA()
  }
}

extension Sequence where Element: Collection {
  @inlinable
  public func _sequenceA() -> [[Element.Element]] {
    let axes = Array(self)
    guard !axes.contains(where: \.isEmpty) else { return [] }

    let columns = axes.map { Array($0) }
    let count = columns.reduce(1) { $0 * $1.count }
    return (0..<count).map { row in
      var blockSize = count
      return columns.map { column in
        blockSize /= column.count
        return column[(row / blockSize) % column.count]
      }
    }
  }
}

extension LazySequenceProtocol where Element: Collection {
  @inlinable
  public func _sequenceA() -> some Sequence<[Element.Element]> & LazySequenceProtocol {
    var axes = [Element]()
    for axis in self {
      axes.append(axis)
      if axis.isEmpty { break }
    }
    let starts = axes.map(\.startIndex)
    let empty = axes.last?.isEmpty == true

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
    }.lazy
  }
}
