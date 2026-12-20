extension Sequence {
  /// Builds one output per element using the previously selected values.
  /// Returning nil stops the traversal and discards the entire prefix.
  /// Unlike `compactMap`, this method never skips a failed element.
  ///
  /// - Parameter next: Computes the next value from the output prefix and input.
  /// - Returns: The completed array on success, empty for empty input.
  /// - Complexity: O(n) time for constant-time steps that do not retain
  ///   prefixes, and O(n) output storage. Retaining prefixes can cause
  ///   quadratic copying.
  @inlinable
  public func compactSelections<Value>(_ next: ([Value], Element) -> Value?) -> [Value]? {
    var prefix = [Value]()
    for x in self {
      guard let value = next(prefix, x) else { return nil }
      prefix.append(value)
    }
    return prefix
  }
}
