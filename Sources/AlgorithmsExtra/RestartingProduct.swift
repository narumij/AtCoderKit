/// Pairs each left element with a fresh traversal of the right sequence.
///
///     let pairs = product([1, 2], restarting: { (3...4).makeIterator() })
///     // (1, 3), (1, 4), (2, 3), (2, 4)
///
/// - Parameters:
///   - left: The sequence driving the outer loop.
///   - makeRight: Creates a new sequence for each left element visited.
///     Use this overload when the right side only supports one pass.
/// - Returns: A lazy sequence of pairs in nested-loop order.
/// - Complexity: O(1) to create. Iteration retains one active right
///   iterator at a time and does not buffer its elements.
@inlinable
public func product<Left: Sequence, Right: Sequence>(
  _ left: Left,
  restarting makeRight: @escaping () -> Right
) -> some Sequence<(Left.Element, Right.Element)> {
  left.lazy.flatMap { x in makeRight().lazy.map { (x, $0) } }
}
