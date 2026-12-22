extension Sequence {
  /// Builds one output per element using the previously selected values.
  /// The first failure stops traversal and is returned unchanged.
  /// No partial prefix is returned on failure.
  ///
  /// - Parameter next: Computes the next value from the output prefix and input.
  /// - Returns: The completed array on success, empty for empty input.
  /// - Complexity: O(n) time for constant-time steps that do not retain
  ///   prefixes, and O(n) output storage. Retaining prefixes can cause
  ///   quadratic copying.
  @inlinable
  public func resultSelections<Selection, Failure: Error>(
    _ next: ([Selection], Element) -> Result<Selection, Failure>
  ) -> Result<[Selection], Failure> {
    #if false
    resultReduce([Selection]()) { prefix, element in
      next(prefix, element).map { prefix + [$0] }
    }
    #else
    var prefix = [Selection]()
    for x in self {
      switch next(prefix, x) {
      case .success(let value): prefix.append(value)
      case .failure(let error): return .failure(error)
      }
    }
    return .success(prefix)
    #endif
  }
}
