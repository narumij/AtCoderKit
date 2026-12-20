extension Sequence {
  /// Transforms each element once, then lazily enumerates the Cartesian product.
  /// The last collection varies fastest. An empty axis yields no rows.
  /// Empty input yields one empty row.
  ///
  ///     Array([1, 2].flatCollect { [$0, -$0] })
  ///     // [[1, 2], [1, -2], [-1, 2], [-1, -2]]
  ///
  /// - Complexity: O(n) setup time for constant-time transformations and
  ///   O(n) time per row for n axes.
  @inlinable
  public func flatCollect<Choices: Collection>(
    _ transform: (Element) -> Choices
  ) -> some Sequence<[Choices.Element]> {
    map(transform).cartesianProduct()
  }
}

extension Sequence where Element: Collection {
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
