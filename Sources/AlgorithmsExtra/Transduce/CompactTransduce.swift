extension Sequence {
  /// Transforms elements with a running state until the first nil.
  /// A nil output ends traversal and discards both the state and outputs.
  /// Use `transduce` if nil should occupy one position in the output array.
  ///
  /// - Parameters:
  ///   - initial: The state before processing the first element.
  ///   - step: Updates the state and produces one output on success.
  /// - Returns: On success, the final state and outputs in input order.
  ///   Empty input succeeds with the initial state and no outputs.
  /// - Throws: The first error thrown by `step`. No further input is read.
  /// - Complexity: O(n) time for constant-time steps and O(n) output storage.
  @inlinable
  public func compactTransduce<State, Output>(
    _ initial: State, _ step: (inout State, Element) throws -> Output?
  ) rethrows -> (state: State, outputs: [Output])? {
    var state = initial
    guard let outputs = try compactCollect({ try step(&state, $0) }) else { return nil }
    return (state, outputs)
  }
}
