import AlgorithmsExtra

extension Collection {
  /// Returns all ordered selections of `k` elements, allowing repetition.
  ///
  /// Each position in a result can draw from the entire collection. The last
  /// position changes fastest, following the order of the original collection.
  ///
  ///     let bits = [0, 1]
  ///     for pair in bits.repeatedPermutations(ofCount: 2) {
  ///         print(pair)
  ///     }
  ///     // [0, 0]
  ///     // [0, 1]
  ///     // [1, 0]
  ///     // [1, 1]
  ///
  /// Equal elements at different indices count as separate choices. For
  /// example, `[7, 7].repeatedPermutations(ofCount: 2)` yields `[7, 7]`
  /// four times.
  ///
  /// - Parameter k: The number of elements in each result. Must be nonnegative.
  /// - Returns: A sequence that produces one array at a time. For a collection
  ///   of n elements, it yields nᵏ arrays. A length of zero always yields one
  ///   empty array, even when the collection is empty. An empty collection
  ///   yields no arrays for a positive length.
  /// - Complexity: O(k) time to create the sequence and O(k) time per result.
  ///   The sequence stores k copies of the collection and O(k) indices.
  @inlinable
  public func repeatedPermutations(ofCount k: Int) -> some Sequence<[Element]> {
    repeatElement(self, count: k).lazy._flatCollect()
  }
}
