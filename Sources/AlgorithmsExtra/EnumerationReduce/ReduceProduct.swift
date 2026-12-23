import Algorithms

extension Sequence where Element: Collection {

  #if true
  /// Folds one choice from each axis, with the last axis varying fastest.
  ///
  /// The outer sequence is consumed at most once. Each prefix contributes
  /// to all of its extensions, so `combine` must preserve earlier results.
  ///
  ///     [[1, 2], [3, 4]].reduceProduct(0) { $0 * 10 + $1 } // [13, 14, 23, 24]
  ///
  /// - Parameters:
  ///   - initial: The result before selecting any elements.
  ///   - combine: Extends a partial result with the next chosen element.
  /// - Returns: All final results. No axes yield `[initial]`. An empty
  ///   axis ends iteration immediately and yields an empty array.
  /// - Complexity: One call per nonempty prefix generated. Stores the
  ///   previous and current arrays of partial results during each step.
  @inlinable
  public func reduceProduct<Result>(
    _ initial: Result,
    _ combine: (Result, Element.Element) throws -> Result
  ) rethrows -> [Result] {
    var results = [initial]
    for axis in self {
      if axis.isEmpty { return [] }
      results = try product(results, axis).map { try combine($0, $1) }
    }
    return results
  }
  #else
  // (codex) The Cartesian product supplies the branches. As in reduce, combine
  // (codex) returns one result per choice. A flatReduceProduct would let combine branch too.
  @inlinable
  public func reduceProduct<Result>(
    _ initial: Result,
    _ combine: @escaping (Result, Element.Element) throws -> Result
  ) rethrows -> [Result] {
    return try flatReduce(initial) { value, axis in
      try axis.map { try combine(value, $0) }
    }
  }
  #endif
}
