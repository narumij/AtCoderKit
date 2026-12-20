import AlgorithmsExtra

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

  /// The root has no incoming branch to supply its count.
  var totalCount: Int {
    branches(root).reduce(endings(root)) { $0 + $1.count }
  }

  /// Returns the ranks occupied by this exact path, or `nil` if none end here.
  @inlinable
  public func rank(_ path: some Sequence<Key>) -> Range<Int>? {
    let match = path.compactReduce((root, 0)) { position, key in
      let (state, start) = position
      var offset = start + endings(state)
      for branch in branches(state) {
        if branch.key == key {
          return branch.count > 0 ? (branch.child, offset) : nil
        }
        offset += branch.count
      }
      return nil
    }
    guard let (state, offset) = match else { return nil }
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
    search: while true {
      let count = endings(state)
      if remaining < count { return path }
      remaining -= count
      for branch in branches(state) {
        if remaining < branch.count {
          path.append(branch.key)
          state = branch.child
          continue search
        }
        remaining -= branch.count
      }
      return nil
    }
  }
}
