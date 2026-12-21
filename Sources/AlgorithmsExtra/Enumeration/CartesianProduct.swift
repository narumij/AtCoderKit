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
  ///     for settings in ranges.cartesianProduct() {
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
  ///     print(Array([[Int]]().cartesianProduct()))
  ///     // [[]]
  ///
  /// Use `flatCollect()` to materialize all rows in an array.
  ///
  /// - Returns: A sequence that produces one array at a time. Its length is
  ///   the product of the inner collection counts. Equal elements at distinct
  ///   positions contribute separate choices.
  /// - Complexity: O(m) time to create the sequence and O(m) time per result,
  ///   where m is the number of inner collections. The sequence stores those
  ///   collections and O(m) indices.
  @inlinable
  public func cartesianProduct() -> some Sequence<[Element.Element]> {
    #if true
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
    #else
    let empty = contains(where: \.isEmpty)
    return lazy.flatSelections { _, axis in empty ? axis.prefix(0) : axis[...] }
    #endif
  }
}
