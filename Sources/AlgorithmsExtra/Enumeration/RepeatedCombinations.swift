extension Collection {
  /// Returns all combinations of `k` elements, allowing repeated selections
  /// from the same position.
  ///
  /// Each combination uses nondecreasing indices. The sequence visits these
  /// index lists in lexicographic order, preserving the input order without
  /// comparing the elements.
  ///
  ///     for pair in [1, 2, 3].repeatedCombinations(ofCount: 2) {
  ///       print(pair)
  ///     }
  ///     // [1, 1]
  ///     // [1, 2]
  ///     // [1, 3]
  ///     // [2, 2]
  ///     // [2, 3]
  ///     // [3, 3]
  ///
  /// Equal elements at distinct positions count as separate choices.
  /// For example, `[7, 7].repeatedCombinations(ofCount: 2)` yields
  /// `[7, 7]` three times.
  ///
  /// - Parameter k: The number of elements in each combination. Must be
  ///   nonnegative and may exceed the size of the collection.
  /// - Returns: A sequence that produces one array at a time. For a nonempty
  ///   collection of n elements, it yields (n + k - 1) choose k arrays.
  ///   A length of zero always yields one empty array. An empty collection
  ///   yields no arrays for a positive length.
  /// - Complexity: O(k) time to create the sequence and O(k) time per result.
  ///   Each iterator uses O(k) additional space.
  @inlinable
  public func repeatedCombinations(ofCount k: Int) -> some Sequence<[Element]> {
    precondition(k >= 0)
    #if true
    let starts = Array(repeating: startIndex, count: k)
    return sequence(state: (indices: starts, done: k > 0 && isEmpty)) { state in
      guard !state.done else { return nil }
      let values = state.indices.map { self[$0] }
      for i in state.indices.indices.reversed() {
        let next = index(after: state.indices[i])
        if next == endIndex { continue }
        for j in i..<k {
          state.indices[j] = next
        }
        return values
      }
      state.done = true
      return values
    }
    #else
    return (0..<k).lazy.flatSelections { (prefix: [Index], _) in
      indices[(prefix.last ?? startIndex)...]
    }.lazy.map { positions in positions.map { self[$0] } }
    #endif
  }
}
