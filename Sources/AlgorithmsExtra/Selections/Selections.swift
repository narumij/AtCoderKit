extension Sequence {
  /// Builds an array from left to right, using earlier outputs to compute each value.
  ///
  /// The closure receives the entire output prefix and the next input element.
  /// It returns exactly one new value. For example, compute vertex depths in
  /// a tree whose parents precede their children, with -1 denoting the root:
  ///
  ///     let depths = [-1, 0, 0, 1].selections { (prefix: [Int], parent) in
  ///       parent == -1 ? 0 : prefix[parent] + 1
  ///     }
  ///     // [0, 1, 1, 2]
  ///
  /// An array returned by the closure is a single value. Use `flatSelections`
  /// to branch over its elements.
  ///
  /// - Parameter next: Computes the next value from the output prefix and input.
  /// - Returns: The completed array, empty for empty input.
  /// - Throws: Any error thrown by `next`.
  /// - Complexity: O(n) time for constant-time steps that do not retain
  ///   prefixes, and O(n) output storage. Retaining prefixes can cause
  ///   quadratic copying.
  @inlinable
  public func selections<Selection>(_ next: ([Selection], Element) throws -> Selection) rethrows -> [Selection] {
    #if true
    var prefix = [Selection]()
    for x in self {
      let value = try next(prefix, x)
      prefix.append(value)
    }
    return prefix
    #else
    try reduce([Selection]()) { prefix, element in
      let value = try next(prefix, element)
      return prefix + [value]
    }
    #endif
  }
}
