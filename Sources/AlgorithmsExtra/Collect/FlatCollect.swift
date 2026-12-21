extension Sequence {
  /// Transforms each input once and returns all combinations of the resulting axes.
  ///
  /// The last axis varies fastest. An empty axis produces no rows. Empty input
  /// produces one empty row. Use `lazy.flatCollect` to defer row enumeration.
  ///
  /// - Parameter transform: Produces the choices for one input.
  /// - Complexity: O(n + n² * r) time for n inputs and r rows, assuming
  ///   constant-time transforms and index operations. Stores all output rows.
  @inlinable
  public func flatCollect<Choices: Collection>(
    _ transform: (Element) -> Choices
  ) -> [[Choices.Element]] {
    let axes = map(transform)
    guard !axes.contains(where: { $0.isEmpty }) else { return [] }
    return axes.flatSelections { _, axis in axis }
  }
}

extension Sequence where Element: Collection {
  /// Returns the Cartesian product in input order, with the last axis varying fastest.
  /// Empty input produces one empty row. An empty axis produces no rows.
  ///
  ///     [[1, 2], [3, 4]].flatCollect()
  ///     // [[1, 3], [1, 4], [2, 3], [2, 4]]
  ///
  /// For a collection of axes, use `cartesianProduct()` to iterate over
  /// the same rows without storing the entire result.
  ///
  /// - Complexity: O(n + n² * r) time for n axes and r rows with constant-time
  ///   index operations, plus storage for the axes and all output rows.
  @inlinable
  public func flatCollect() -> [[Element.Element]] {
    flatCollect { $0 }
  }
}

extension LazySequenceProtocol {
  /// Transforms each element once, then lazily enumerates the Cartesian product.
  /// The last collection varies fastest. An empty axis yields no rows.
  /// Empty input yields one empty row.
  ///
  ///     Array([1, 2].lazy.flatCollect { (x: Int) in [x, -x] })
  ///     // [[1, 2], [1, -2], [-1, 2], [-1, -2]]
  ///
  /// - Complexity: O(n) setup time for constant-time transformations and
  ///   O(n) time per row for n axes.
  @inlinable
  public func flatCollect<Choices: Collection>(
    _ transform: (Element) -> Choices
  ) -> some Sequence<[Choices.Element]> {
    let axes: [Choices] = map(transform)
    return axes.cartesianProduct()
  }
}

extension LazySequenceProtocol where Element: Collection {
  /// Lazily enumerates one choice from each collection, in input order.
  /// The outer sequence is consumed immediately. The last axis varies fastest.
  /// An empty axis yields no rows. Empty input yields one empty row.
  ///
  /// - Complexity: O(n) setup time and O(n) time per row for n axes.
  @inlinable
  public func flatCollect() -> some Sequence<[Element.Element]> {
    flatCollect { $0 }
  }
}
