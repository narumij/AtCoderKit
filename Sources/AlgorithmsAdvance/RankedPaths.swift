/// Maps paths to zero-based rank ranges and ranks back to paths.
///
/// Results ending at a node precede its descendants. Repeated results
/// occupy consecutive ranks. Queries visit only the selected path, but
/// materialize the immediate branches at each expanded node.
public struct RankedPaths<State, Key: Equatable> {
  /// A key, the state it selects, and the number of results below it,
  /// including results ending at that state.
  public typealias Branch = (key: Key, child: State, count: Int)

  @usableFromInline
  internal let root: State
  @usableFromInline
  internal let endings: (State) -> Int
  @usableFromInline
  internal let branches: (State) -> [Branch]

  /// Creates a ranking from a root and ordered, counted branches.
  ///
  /// - Parameters:
  ///   - root: The state for the empty path.
  ///   - endings: The number of results ending exactly at a state.
  ///   - branches: The children in enumeration order, with distinct sibling keys.
  /// - Precondition: Counts are consistent, nonnegative, and total at most
  ///   `Int.max`. Each valid rank must lead to a finite path.
  @inlinable
  public init(
    root: State,
    endings: @escaping (State) -> Int,
    branches: @escaping (State) -> [Branch]
  ) {
    self.root = root
    self.endings = endings
    self.branches = branches
  }

  /// Returns the ranks occupied by this exact path, or `nil` if none end here.
  @inlinable
  public func rank(_ path: some Sequence<Key>) -> Range<Int>? {
    var state = root
    var offset = 0
    for key in path {
      offset += endings(state)
      let choices = branches(state)
      guard let i = choices.firstIndex(where: { $0.key == key }), choices[i].count > 0 else {
        return nil
      }
      for branch in choices[..<i] { offset += branch.count }
      state = choices[i].child
    }
    let count = endings(state)
    return count > 0 ? offset..<(offset + count) : nil
  }

  /// Returns the path at a zero-based rank, or `nil` outside the enumeration.
  @inlinable
  public func unrank(_ index: Int) -> [Key]? {
    guard index >= 0 else { return nil }
    var remaining = index
    var state = root
    var path: [Key] = []
    while true {
      let count = endings(state)
      if remaining < count { return path }
      remaining -= count
      var found = false
      for branch in branches(state) {
        if remaining < branch.count {
          path.append(branch.key)
          state = branch.child
          found = true
          break
        }
        remaining -= branch.count
      }
      if !found { return nil }
    }
  }
}
