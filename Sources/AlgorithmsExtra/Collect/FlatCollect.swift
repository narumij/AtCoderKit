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
    return axes.flatReduce([Choices.Element]()) { values, axis in
      axis.map { values + [$0] }
    }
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
