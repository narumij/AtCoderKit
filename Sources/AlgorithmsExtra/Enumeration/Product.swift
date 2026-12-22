/// Returns the Cartesian product of the given collections, preserving the
/// element type of each collection.
///
/// Each tuple contains one element from each argument, in argument order.
/// The last argument advances fastest. For example, the following loop
/// visits each combination of a row, a column label, and a direction:
///
///     for (row, column, step) in product(1...2, ["A", "B"], [-1, 1]) {
///         print(row, column, step)
///     }
///     // 1 A -1
///     // 1 A 1
///     // 1 B -1
///     // 1 B 1
///     // 2 A -1
///     // 2 A 1
///     // 2 B -1
///     // 2 B 1
///
/// An empty argument collection makes the product empty. With one argument,
/// the sequence yields that collection's elements in order. With no arguments,
/// it yields the empty tuple `()` once.
///
/// When the number of collections is determined at runtime, use
/// `cartesianProduct()` on a collection of collections.
///
/// - Parameter axes: The collections to draw from. Equal elements at distinct
///   positions contribute separate choices.
/// - Returns: A sequence that produces one tuple at a time. The number of
///   tuples is the product of the collection counts.
/// - Complexity: For m random-access collections, O(m) time to create the
///   sequence and O(m) time per tuple. This overload reads each collection's
///   `count` once and indexes from its start for each tuple. For other
///   collections, both setup and each tuple can take O(m + n) time, where
///   n is the sum of the collection counts. The sequence retains its inputs
///   and uses O(m) additional storage.
// (astra) Swift 6.4.4 crashes in GenericSpecializer for the mixed-axis Release test
// (astra) when this parameter-pack overload is marked @inlinable.
@_disfavoredOverload
public func product<each C: Collection>(
  _ axes: repeat each C
) -> AnySequence<(repeat (each C).Element)> {
  var counts = [Int]()
  for axis in repeat each axes {
    counts.append(axis.count)
  }

  let initial = (offsets: Array(repeating: 0, count: counts.count), done: counts.contains(0))
  let rows = sequence(state: initial) { state -> (repeat (each C).Element)? in
    guard !state.done else { return nil }

    var i = 0
    func pick<A: Collection>(_ axis: A) -> A.Element {
      defer { i += 1 }
      return axis[axis.index(axis.startIndex, offsetBy: state.offsets[i])]
    }

    let row = (repeat pick(each axes))
    for j in counts.indices.reversed() {
      state.offsets[j] += 1
      if state.offsets[j] < counts[j] { return row }
      state.offsets[j] = 0
    }
    state.done = true
    return row
  }
  return AnySequence(rows)
}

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
