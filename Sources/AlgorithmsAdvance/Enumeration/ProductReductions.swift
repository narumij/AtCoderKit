import Algorithms

extension Sequence where Element: Collection {
  /// Lazily returns the Cartesian product reductions for each prefix of the axes.
  ///
  /// The first array contains only `initial`. Each subsequent array extends
  /// every result from the preceding array with each choice on the next axis.
  /// The last axis varies fastest, and equal results remain separate.
  ///
  ///     let layers = [[1, 2], [3, 4]].productReductions(0, +)
  ///     Array(layers) // [[0], [1, 2], [4, 5, 5, 6]]
  ///
  /// An empty axis produces an empty array for that prefix and every
  /// subsequent prefix. Use `AlgorithmsExtra`’s `reduceProduct(_:_:)` for the final array alone.
  ///
  /// Each traversal uses one input iterator. The result can be traversed
  /// again if the input supports repeated traversal.
  ///
  /// - Parameters:
  ///   - initial: The result before selecting any elements.
  ///   - combine: Extends a partial result without modifying earlier results.
  /// - Returns: A sequence that consumes one axis per array after the first.
  /// - Complexity: One call to `combine` per element of each requested array
  ///   after the first. Each step stores the previous and current arrays.
  @inlinable
  public func productReductions<Result>(
    _ initial: Result,
    _ combine: @escaping (Result, Element.Element) -> Result
  ) -> some Sequence<[Result]> {
    let start = (input: Iterator?.none, results: [initial])
    return sequence(state: start) { cursor in
      if cursor.input == nil {
        cursor.input = makeIterator()
        return cursor.results
      }
      guard let axis = cursor.input?.next() else { return nil }
      if cursor.results.isEmpty || axis.isEmpty {
        cursor.results = []
      } else {
        cursor.results = product(cursor.results, axis).map { combine($0, $1) }
      }
      return cursor.results
    }
  }
}
