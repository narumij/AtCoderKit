extension Sequence {
  /// Folds the sequence from left to right, stopping at the first nil.
  /// Unlike compactMap, a failed step ends the entire operation.
  /// An empty sequence returns the initial state.
  ///
  /// - Complexity: O(n) time for constant-time steps.
  @inlinable
  public func compactReduce<State>(
    _ initial: State, _ step: (State, Element) throws -> State?
  ) rethrows -> State? {
    var state = initial
    for element in self {
      guard let next = try step(state, element) else { return nil }
      state = next
    }
    return state
  }

  /// Folds the sequence until a step fails, returning that failure unchanged.
  /// An empty sequence succeeds with the initial state.
  ///
  /// - Complexity: O(n) time for constant-time steps.
  @inlinable
  public func resultReduce<State, Failure: Error>(
    _ initial: State, _ step: (State, Element) -> Result<State, Failure>
  ) -> Result<State, Failure> {
    var state = initial
    for element in self {
      switch step(state, element) {
      case .success(let next): state = next
      case .failure(let error): return .failure(error)
      }
    }
    return .success(state)
  }

  /// Returns all transformed values in order, or nil at the first failed conversion.
  /// No further elements are read after a failure. Empty input yields an empty array.
  ///
  ///     ["1", "x"].compactCollect { Int($0) } // nil
  ///
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func compactCollect<Value>(_ transform: (Element) -> Value?) -> [Value]? {
    var values = [Value]()
    for element in self {
      guard let value = transform(element) else { return nil }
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

  /// Collects successful transformations in order, stopping at the first failure.
  /// An empty sequence succeeds with an empty array.
  ///
  /// - Complexity: O(n) time for a constant-time transform.
  @inlinable
  public func resultCollect<Value, Failure: Error>(
    _ transform: (Element) -> Result<Value, Failure>
  ) -> Result<[Value], Failure> {
    var values = [Value]()
    for element in self {
      switch transform(element) {
      case .success(let value): values.append(value)
      case .failure(let error): return .failure(error)
      }
    }
    return .success(values)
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

  /// Transforms each element once, then lazily enumerates the Cartesian product.
  /// The last collection varies fastest. An empty axis yields no rows.
  /// Empty input yields one empty row.
  ///
  ///     Array([1, 2].flatCollect { [$0, -$0] })
  ///     // [[1, 2], [1, -2], [-1, 2], [-1, -2]]
  ///
  /// - Complexity: O(n) setup time for constant-time transformations and
  ///   O(n) time per row for n axes.
  @inlinable
  public func flatCollect<Choices: Collection>(
    _ transform: (Element) -> Choices
  ) -> some Sequence<[Choices.Element]> {
    map(transform).cartesianProduct()
  }
}

extension Sequence where Element: Collection {
  /// Lazily enumerates one choice from each collection, in input order.
  /// The outer sequence is consumed immediately. The last axis varies fastest.
  /// An empty axis yields no rows. Empty input yields one empty row.
  ///
  /// - Complexity: O(n) setup time and O(n) time per row for n axes.
  @inlinable
  public func flatCollect() -> some Sequence<[Element.Element]> {
    flatCollect { $0 }
  }
}
