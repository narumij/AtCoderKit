extension LazySequenceProtocol {
  /// Lazily yields the accumulator after each input, excluding the initial value.
  /// Each iterator starts at the initial value and reads one input per output.
  /// An empty input produces no values. Use Swift's unlabeled `reduce(_:_:)`
  /// when you need only the final value.
  ///
  ///     let sums = (1...).lazy._reduce(initial: 0, +)
  ///     // Array(sums.prefix(3)) == [1, 3, 6]
  ///
  /// - Complexity: O(1) to create. Each output requires one call to combine.
  @inlinable
  package func _reduce<Result>(
    initial: Result, _ combine: @escaping (consuming Result, Element) -> Result
  ) -> some Sequence<Result> {
    AnySequence<Result> {
      var state: Result? = .some(initial)
      return self.elements.lazy.map { element in
        let next = combine(state.take()!, element)
        state = .some(next)
        return next
      }.makeIterator()
    }
  }
}
