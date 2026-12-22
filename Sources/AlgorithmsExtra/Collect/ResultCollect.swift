extension Sequence {
  /// Collects successful transformations in order, stopping at the first failure.
  /// An empty sequence succeeds with an empty array.
  ///
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func resultCollect<Success, Failure: Error>(
    _ transform: (Element) -> Result<Success, Failure>
  ) -> Result<[Success], Failure> {
    #if false
    resultSelections { _, element in transform(element) }
    #else
    var values = [Success]()
    for element in self {
      switch transform(element) {
      case .success(let value): values.append(value)
      case .failure(let error): return .failure(error)
      }
    }
    return .success(values)
    #endif
  }

  /// Collects success values in order, returning the first failure unchanged.
  /// An empty sequence succeeds with an empty array.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public func resultCollect<Success, Failure: Error>() -> Result<[Success], Failure>
  where Element == Result<Success, Failure> {
    resultCollect { $0 }
  }
}
