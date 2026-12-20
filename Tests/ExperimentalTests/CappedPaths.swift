/// 各枝の件数は min(実際の件数, limit) まで求めればよい。
/// 同じ経路で終わる結果は子孫より先に並ぶ。
struct CappedPaths<State, Key> {
  typealias Branch = (key: Key, child: State, count: UInt)

  let root: State
  let endings: (State) -> UInt
  let branches: (State, UInt) -> [Branch]

  func unrank(_ index: Int) -> [Key]? {
    guard index >= 0 else { return nil }
    var offset = UInt(index)
    var state = root
    var path: [Key] = []
    search: while true {
      let count = endings(state)
      if offset < count { return path }
      offset -= count
      for branch in branches(state, offset + 1) {
        if offset < branch.count {
          path.append(branch.key)
          state = branch.child
          continue search
        }
        offset -= branch.count
      }
      return nil
    }
  }
}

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
