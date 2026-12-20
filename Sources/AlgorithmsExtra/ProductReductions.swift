import Algorithms

extension Sequence where Element: Collection {

  /// Folds one choice from each axis, with the last axis varying fastest.
  ///
  /// The outer sequence is consumed at most once. Each prefix contributes
  /// to all of its extensions, so `combine` must preserve earlier results.
  ///
  ///     [[1, 2], [3, 4]].productReductions(0) { $0 * 10 + $1 } // [13, 14, 23, 24]
  ///
  /// - Parameters:
  ///   - initial: The result before selecting any elements.
  ///   - combine: Extends a partial result with the next chosen element.
  /// - Returns: All final results. No axes yield `[initial]`. An empty
  ///   axis ends iteration immediately and yields an empty array.
  /// - Complexity: One call per nonempty prefix generated. Stores the
  ///   previous and current arrays of partial results during each step.
  @inlinable
  public func productReductions<Result>(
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
}

#if false
extension Collection where Element: Collection {
  func productReductions<Result>(
    _ initial: Result,
    _ combine: @escaping (Result, Element.Element) -> Result
  ) -> some Sequence<Result> {
    let empty = contains(where: \.isEmpty)
    return flatReduce(initial) { value, axis in
      (empty ? axis.prefix(0) : axis[...]).lazy.map { combine(value, $0) }
    }
  }
}
#endif
