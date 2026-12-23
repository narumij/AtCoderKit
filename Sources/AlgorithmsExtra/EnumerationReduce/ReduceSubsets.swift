extension Sequence {
  /// Returns the reduction of each subset of the sequence, in bit mask order.
  ///
  /// Bit zero selects the first element, bit one selects the second, and so on.
  /// Each subset is reduced in input order. Equal elements at different
  /// positions are separate choices.
  ///
  ///     let sums = [2, 5, 9].reduceSubsets(0, +)
  ///     // [0, 2, 5, 7, 9, 11, 14, 16]
  ///     print(sums[0b101])  // 11, from 2 + 9
  ///
  /// The result starts with the empty subset. For each new element, the
  /// existing entries represent subsets that omit it. Appending a second
  /// half that includes it sets the next bit in each corresponding index.
  ///
  ///     // Start:    [0]
  ///     // After 2:  [0, 2]
  ///     // After 5:  [0, 2, 5, 7]
  ///     // After 9:  [0, 2, 5, 7, 9, 11, 14, 16]
  ///
  /// - Parameters:
  ///   - initial: The result for the empty subset, at index zero.
  ///   - combine: Combines a previous result with one element.
  ///     Earlier results are reused, so the closure must leave them unchanged.
  /// - Returns: An array of 2ⁿ results for n input elements. An empty input
  ///   yields an array containing only `initial`.
  /// - Throws: Any error thrown by `combine`.
  /// - Complexity: One pass over the input and 2ⁿ − 1 calls to
  ///   `combine`. All 2ⁿ results are stored in memory.
  @inlinable
  public func reduceSubsets<Result>(
    _ initial: Result,
    _ combine: (Result, Element) throws -> Result
  ) rethrows -> [Result] {
    #if false
    return try reduce([initial]) { results, element in
      try results + results.map { try combine($0, element) }
    }
    #else
    var results = [initial]
    for element in self {
      for mask in 0..<results.count {
        let next = try combine(results[mask], element)
        results.append(next)
      }
    }
    return results
    #endif
  }
}
