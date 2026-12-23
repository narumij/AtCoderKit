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
    return axes.flatCollect()
  }
}

extension Collection where Element: Collection {
  /// Returns the Cartesian product of the collections in this collection.
  ///
  /// Each result is an array containing one element from each inner collection,
  /// in order. The last collection advances fastest, just as it would in the
  /// innermost of a series of nested loops.
  ///
  /// Use this method when the number of collections is determined at runtime.
  /// For example, to generate all settings for three controls with different
  /// ranges of values:
  ///
  ///     let ranges = [1...2, 0...0, 3...4]
  ///     for settings in ranges.flatCollect() {
  ///         print(settings)
  ///     }
  ///     // [1, 0, 3]
  ///     // [1, 0, 4]
  ///     // [2, 0, 3]
  ///     // [2, 0, 4]
  ///
  /// If any inner collection is empty, there are no results. If the outer
  /// collection is empty, there is exactly one way to choose no elements:
  ///
  ///     print(Array([[Int]]().flatCollect()))
  ///     // [[]]
  ///
  /// Use `flatCollect { $0 }` to materialize all rows in an array.
  ///
  /// - Returns: A sequence that produces one array at a time. Its length is
  ///   the product of the inner collection counts. Equal elements at distinct
  ///   positions contribute separate choices.
  /// - Complexity: O(m) time to create the sequence and O(m) time per result,
  ///   where m is the number of inner collections. The sequence stores those
  ///   collections and O(m) indices.
  @inlinable
  public func flatCollect() -> some Sequence<[Element.Element]> {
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
