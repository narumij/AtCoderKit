import Collections

private struct Entry<Distance: Comparable>: Comparable {
  let distance: Distance
  let vertex: Int

  static func < (lhs: Self, rhs: Self) -> Bool {
    (lhs.distance, lhs.vertex) < (rhs.distance, rhs.vertex)
  }
}

/// 頂点 0..<count の最短距離を求める。到達できない頂点には infinity が残る。
/// visit は確定した頂点と距離を受け取り、relax に遷移先とそこまでの累積距離を渡す。
/// 各遷移の累積距離は元の距離以上で、元の距離に対して単調非減少とする。
/// infinity は初期値を含むすべての有限距離より大きい値を指定する。
public func dijkstra<Distance: Comparable>(
  count: Int,
  from start: Int,
  initial: Distance,
  infinity: Distance,
  _ visit: (Int, Distance, (Int, Distance) -> Void) -> Void
) -> [Distance] {
  var dist = Array(repeating: infinity, count: count)
  var heap = Heap<Entry<Distance>>()

  func relax(_ v: Int, _ d: Distance) {
    guard d < dist[v] else { return }
    dist[v] = d
    heap.insert(Entry(distance: d, vertex: v))
  }

  relax(start, initial)
  while let entry = heap.popMin() {
    let v = entry.vertex
    guard entry.distance == dist[v] else { continue }
    visit(v, entry.distance, relax)
  }
  return dist
}
