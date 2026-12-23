extension Sequence {
  /// An alias for `map(_:)` that collects one output per input, in order.
  ///
  /// ```swift
  /// [1, 2, 3].collect { $0 * 2 } // [2, 4, 6]
  /// ```
  ///
  /// - Throws: The first error thrown by `transform`.
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func collect<Output>(_ transform: @escaping (Element) throws -> Output) rethrows -> [Output] {
    try map(transform)
  }
}

extension LazySequenceProtocol {
  /// An alias for lazy `map(_:)` that transforms elements on demand.
  ///
  /// - Complexity: O(1) time to create the sequence.
  @inlinable
  public func collect<Output>(
    _ transform: @escaping (Element) -> Output
  ) -> LazyMapSequence<Elements, Output> {
    map(transform)
  }
}
