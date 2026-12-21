import AlgorithmsAdvance

func cappedPermutations(of n: Int, taking k: Int) -> CappedPaths<[Int], Int>? {
  guard n >= 0, (0...n).contains(k) else { return nil }
  let unused = n - k
  return CappedPaths(root: Array(0..<n), endings: { $0.count == unused ? 1 : 0 }) {
    available, limit in
    guard available.count > unused else { return [] }
    var size: UInt = 1
    for factor in (unused + 1)..<available.count {
      if size > limit / UInt(factor) {
        size = limit
        break
      }
      size *= UInt(factor)
    }
    return available.indices.map { i in
      var child = available
      let key = child.remove(at: i)
      return (key, child, size)
    }
  }
}
