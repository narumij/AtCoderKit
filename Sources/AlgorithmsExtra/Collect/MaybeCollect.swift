extension Sequence {
  /// Returns all transformed values in order, or nil at the first failed conversion.
  /// No further elements are read after a failure. Empty input yields an empty array.
  ///
  ///     ["1", "x"].maybeCollect { Int($0) } // nil
  ///
  /// - Throws: The first error thrown by `transform`. No further input is read.
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func maybeCollect<Value>(_ transform: (Element) throws -> Value?) rethrows -> [Value]? {
    #if true
    var values = [Value]()
    for element in self {
      guard let value = try transform(element) else { return nil }
      values.append(value)
    }
    return values
    #else
    try maybeSelections { _, element in try transform(element) }
    #endif
  }

  /// An alias for `maybeCollect(_:)` that returns nil at the first failed conversion.
  /// Unlike `compactMap(_:)`, it stops reading the input at that point.
  ///
  ///     ["1", "2"].maybeMap { Int($0) } // Optional([1, 2])
  ///     ["1", "x"].maybeMap { Int($0) } // nil
  ///
  /// - Throws: The first error thrown by `transform`.
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func maybeMap<Value>(_ transform: (Element) throws -> Value?) rethrows -> [Value]? {
    try maybeCollect(transform)
  }

  /// Unwraps all elements in order, returning nil at the first nil.
  /// An empty sequence yields an empty array.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public func maybeCollect<Value>() -> [Value]? where Element == Value? {
    maybeCollect { $0 }
  }
}
