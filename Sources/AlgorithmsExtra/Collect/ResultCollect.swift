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
    resultReduce([Success]()) { values, element in
      transform(element).map { values + [$0] }
    }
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
}
