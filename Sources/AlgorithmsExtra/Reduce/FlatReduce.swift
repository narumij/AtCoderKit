extension Sequence {
  /// Returns the final states of all branches in candidate order, including duplicates.
  ///
  /// Each input advances the entire frontier before the next input is read.
  /// An empty input returns only the initial state. A branch with no choices ends.
  /// Use `lazy.flatReduce` for depth-first evaluation or to stop early.
  ///
  ///     let sums = [1, 2].flatReduce(0) { s, x in [s, s + x] }
  ///     // [0, 2, 1, 3]
  ///
  /// - Parameters:
  ///   - initial: The state before the first input.
  ///   - step: Returns the finite sequence of successor states for a branch.
  /// - Throws: The first error from `step`, without reading further inputs.
  /// - Complexity: Time proportional to the visited nodes plus the cost of
  ///   generating and iterating choices. Stores two adjacent frontiers at most.
  @inlinable
  public func flatReduce<Result, Choices: Sequence>(
    _ initial: Result, _ step: (Result, Element) throws -> Choices
  ) rethrows -> [Result] where Choices.Element == Result {
    var states = [initial]
    for element in self {
      states = try states.flatMap { try step($0, element) }
      if states.isEmpty { break }
    }
    return states
  }
}

extension LazyCollectionProtocol {

  /// Lazily returns the final states of a reduction that can branch at each step.
  ///
  /// Where `reduce` returns one next state, `step` returns a sequence of
  /// possible next states. An empty sequence ends that branch. Each result
  /// represents a path that consumed the entire collection.
  ///
  /// For example, choose one digit from each row to form a number:
  ///
  ///     let rows = [[1, 2], [3, 4], [5, 6]]
  ///     let numbers = rows.lazy.flatReduce(0) { value, digits in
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
  public func flatReduce<Result, Choices: Sequence>(
    _ initial: Result,
    _ step: @escaping (Result, Element) -> Choices
  ) -> some Sequence<Result> where Choices.Element == Result {
    let start = (started: false, stack: [(next: Index, choices: Choices.Iterator)]())
    return sequence(state: start) { search -> Result? in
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
