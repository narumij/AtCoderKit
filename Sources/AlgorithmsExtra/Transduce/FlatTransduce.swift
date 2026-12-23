extension Collection {
  /// Returns the final accumulator and ordered outputs of every complete path.
  ///
  /// Each step advances all paths of the same depth. An empty input yields
  /// one path with the initial accumulator and no outputs. Empty choices prune a path.
  /// Use `lazy.flatTransduce` for depth-first evaluation or partial consumption.
  ///
  /// - Parameters:
  ///   - initial: The accumulator before the first input.
  ///   - step: Produces a finite sequence of (next accumulator, output) pairs.
  /// - Complexity: Each extension copies the output prefix in linear time,
  ///   in addition to candidate generation. Stores up to two levels of paths.
  @_disfavoredOverload
  @inlinable
  public func flatTransduce<Accumulator, Output, Choices: Sequence>(
    _ initial: Accumulator, _ step: @escaping (Accumulator, Element) -> Choices
  ) -> [(accumulator: Accumulator, outputs: [Output])] where Choices.Element == (Accumulator, Output) {
    typealias Path = (accumulator: Accumulator, outputs: [Output])
    return flatReduce(Path(initial, [])) { path, element in
      step(path.accumulator, element).map { next, output in
        Path(next, path.outputs + [output])
      }
    }
  }
}

extension LazySequenceProtocol {
  /// Lazily enumerates complete paths, retaining a final accumulator and one output
  /// per input element on each path.
  ///
  /// Each candidate specifies its own next accumulator and output. An empty candidate
  /// sequence prunes only that branch. Results follow depth-first traversal in
  /// candidate order, including duplicates. Empty input yields a single pair
  /// containing the initial accumulator and an empty output array.
  ///
  ///     let paths = [1, 2].lazy.flatTransduce(0) { sum, x in
  ///       [(sum, false), (sum + x, true)]
  ///     }
  ///     // Accumulators: 0, 2, 1, 3. Outputs record which elements were taken.
  ///
  /// Each iterator reads the input once and reuses cached elements across branches.
  ///
  /// - Parameters:
  ///   - initial: The accumulator before making any choices.
  ///   - step: Returns ordered (next accumulator, output) pairs for one input.
  /// - Returns: A lazy sequence of completed paths.
  /// - Complexity: O(1) amortized time per edge and O(n) time per returned
  ///   path of length n, excluding candidate generation and iteration.
  ///   The traversal uses O(n) storage excluding candidate iterators.
  @inlinable
  public func flatTransduce<Accumulator, Output, Choices: Sequence>(
    _ initial: Accumulator, _ step: @escaping (Accumulator, Element) -> Choices
  ) -> some Sequence<(accumulator: Accumulator, outputs: [Output])> & LazySequenceProtocol where Choices.Element == (Accumulator, Output) {
    #if false
    typealias Path = (accumulator: Accumulator, outputs: [Output])
    return self.flatReduce(Path(initial, [])) { path, element in
      step(path.accumulator, element).lazy.map { next, output in
        Path(next, path.outputs + [output])
      }
    }
    #else
    typealias Frame = (element: Element, choices: Choices.Iterator?)
    let start = (started: false, input: Iterator?.none, frames: [Frame](), prefix: [Output]())
    return sequence(state: start) { search in
      if !search.started {
        search.started = true
        search.input = self.makeIterator()
        guard let element = search.input?.next() else { return (accumulator: initial, outputs: []) }
        let first = step(initial, element)
        search.frames.append((element, first.makeIterator()))
      }
      while !search.frames.isEmpty {
        let depth = search.prefix.count
        guard let (accumulator, output) = search.frames[depth].choices?.next() else {
          search.frames[depth].choices = nil
          guard depth > 0 else { return nil }
          search.prefix.removeLast()
          continue
        }
        let next = depth + 1
        if next == search.frames.count {
          guard let element = search.input?.next() else {
            search.input = nil
            return (accumulator: accumulator, outputs: search.prefix + [output])
          }
          search.frames.append((element, nil))
        }
        search.prefix.append(output)
        let children = step(accumulator, search.frames[next].element)
        search.frames[next].choices = children.makeIterator()
      }
      return nil
    }.lazy
    #endif
  }
}
