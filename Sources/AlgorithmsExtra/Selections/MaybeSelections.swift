extension Sequence {
  /// Builds one output per element using the previously selected values.
  /// Returning nil stops the traversal and discards the entire prefix.
  /// Unlike `compactMap`, this method never skips a failed element.
  ///
  /// - Parameter next: Computes the next value from the output prefix and input.
  /// - Returns: The completed array on success, empty for empty input.
  /// - Throws: The first error thrown by `next`. No further input is read.
  /// - Complexity: O(n) time for constant-time steps that do not retain
  ///   prefixes, and O(n) output storage. Retaining prefixes can cause
  ///   quadratic copying.
  @inlinable
  public func maybeSelections<Selection>(_ next: ([Selection], Element) throws -> Selection?) rethrows -> [Selection]? {
    #if false
    try maybeReduce([Selection]()) { prefix, element in
      try next(prefix, element).map { prefix + [$0] }
    }
    #else
    var prefix = [Selection]()
    for x in self {
      guard let value = try next(prefix, x) else { return nil }
      prefix.append(value)
    }
    return prefix
    #endif
  }
}
