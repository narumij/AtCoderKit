extension RankedPathReductions {
  /// start..<r の集計値が条件を満たす最大の r。空区間で真、右に広げて偽になれば以後も偽とする。
  public func maxRight(from start: Int, while accepts: (Value) -> Bool) -> Int? {
    let size = count(root)
    guard (0...size).contains(start), accepts(identity) else { return nil }
    var result = identity
    var stack = [(root, 0)]
    while let (node, lower) = stack.popLast() {
      let length = count(node)
      let upper = lower + length
      if length == 0 || upper <= start { continue }
      if start <= lower {
        let next = combine(result, aggregate(node))
        if accepts(next) {
          result = next
          continue
        }
        if length == 1 { return lower }
      }
      var offset = upper
      for child in children(node).reversed() {
        offset -= count(child)
        stack.append((child, offset))
        if offset <= start { break }
      }
    }
    return size
  }

  /// l..<end の集計値が条件を満たす最小の l。空区間で真、左に広げて偽になれば以後も偽とする。
  public func minLeft(before end: Int, while accepts: (Value) -> Bool) -> Int? {
    guard (0...count(root)).contains(end), accepts(identity) else { return nil }
    var result = identity
    var stack = [(root, 0)]
    while let (node, lower) = stack.popLast() {
      let length = count(node)
      let upper = lower + length
      if length == 0 || lower >= end { continue }
      if upper <= end {
        let next = combine(aggregate(node), result)
        if accepts(next) {
          result = next
          continue
        }
        if length == 1 { return upper }
      }
      var offset = lower
      for child in children(node) {
        stack.append((child, offset))
        offset += count(child)
        if offset >= end { break }
      }
    }
    return 0
  }
}
