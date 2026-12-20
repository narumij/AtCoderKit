extension Collection {

  /// Lazily returns the final states of a reduction that can branch at each step.
  ///
  /// Where `reduce` returns one next state, `step` returns a sequence of
  /// possible next states. An empty sequence ends that branch. Each result
  /// represents a path that consumed the entire collection.
  ///
  /// For example, choose one digit from each row to form a number:
  ///
  ///     let rows = [[1, 2], [3, 4], [5, 6]]
  ///     let numbers = rows.flatReduce(0) { value, digits in
  ///       digits.lazy.map { value * 10 + $0 }
  ///     }
  ///     print(Array(numbers.prefix(3)))  // [135, 136, 145]
  ///
  /// For finite inputs and a pure step, the result order matches:
  ///
  ///     rows.reduce([0]) { states, digits in
  ///       states.flatMap { value in digits.map { value * 10 + $0 } }
  ///     }
  ///
  /// Iteration explores one branch at a time, depth first, in the order
  /// supplied by each sequence. Stopping early leaves later branches
  /// unexplored. An infinite branch of choices can prevent later results
  /// from being reached.
  ///
  /// - Parameters:
  ///   - initial: The state before consuming the first element.
  ///   - step: Returns the possible next states for a state and an element.
  ///     Each returned sequence is traversed at most once.
  /// - Returns: A lazy sequence of final states, preserving duplicates.
  ///   An empty input yields only `initial`.
  /// - Complexity: O(1) to create the sequence. Iteration stores at most
  ///   one index and one candidate iterator per input element, plus any
  ///   storage retained by those iterators. Work depends on the number of
  ///   branches visited and the cost of generating their candidates.
  @inlinable
  public func flatReduce<State, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next
  ) -> some Sequence<State> where Next.Element == State {
    let start = (started: false, stack: [(next: Index, choices: Next.Iterator)]())
    return sequence(state: start) { search -> State? in
      if !search.started {
        search.started = true
        guard !isEmpty else { return .some(initial) }
        let choices = step(initial, self[startIndex])
        search.stack.append((index(after: startIndex), choices.makeIterator()))
      }

      while let top = search.stack.indices.last {
        guard let value = search.stack[top].choices.next() else {
          search.stack.removeLast()
          continue
        }
        let i = search.stack[top].next
        if i == endIndex { return .some(value) }
        let choices = step(value, self[i])
        search.stack.append((index(after: i), choices.makeIterator()))
      }
      return nil
    }
  }
}
