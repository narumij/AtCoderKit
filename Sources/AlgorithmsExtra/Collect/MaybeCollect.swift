extension Sequence {
  /// Returns all transformed values in order, or nil at the first failed conversion.
  /// No further elements are read after a failure. Empty input yields an empty array.
  ///
  ///     ["1", "x"].maybeCollect { Int($0) } // nil
  ///
  /// - Throws: The first error thrown by `transform`. No further input is read.
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func maybeCollect<Wrapped>(_ transform: (Element) throws -> Wrapped?) rethrows -> [Wrapped]? {
    #if false
    try maybeReduce([Wrapped]()) { values, element in
      try transform(element).map { values + [$0] }
    }
    #else
    var values = [Wrapped]()
    for element in self {
      guard let value = try transform(element) else { return nil }
      values.append(value)
    }
    return values
    #endif
  }
}
