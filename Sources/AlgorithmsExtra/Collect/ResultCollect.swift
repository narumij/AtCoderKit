extension Sequence {
  /// Collects successful transformations in order, stopping at the first failure.
  /// An empty sequence succeeds with an empty array.
  ///
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func resultCollect<Value, Failure: Error>(
    _ transform: (Element) -> Result<Value, Failure>
  ) -> Result<[Value], Failure> {
    #if true
    var values = [Value]()
    for element in self {
      switch transform(element) {
      case .success(let value): values.append(value)
      case .failure(let error): return .failure(error)
      }
    }
    return .success(values)
    #else
    resultSelections { _, element in transform(element) }
    #endif
  }

  /// Collects success values in order, returning the first failure unchanged.
  /// An empty sequence succeeds with an empty array.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public func resultCollect<Value, Failure: Error>() -> Result<[Value], Failure>
  where Element == Result<Value, Failure> {
    resultCollect { $0 }
  }
}
