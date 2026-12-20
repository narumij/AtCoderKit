extension Sequence {
  /// Returns all transformed values in order, or nil at the first failed conversion.
  /// No further elements are read after a failure. Empty input yields an empty array.
  ///
  ///     ["1", "x"].compactCollect { Int($0) } // nil
  ///
  /// - Throws: The first error thrown by `transform`. No further input is read.
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func compactCollect<Value>(_ transform: (Element) throws -> Value?) rethrows -> [Value]? {
    var values = [Value]()
    for element in self {
      guard let value = try transform(element) else { return nil }
      values.append(value)
    }
    return values
  }

  /// Unwraps all elements in order, returning nil at the first nil.
  /// An empty sequence yields an empty array.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public func compactCollect<Value>() -> [Value]? where Element == Value? {
    compactCollect { $0 }
  }
}
