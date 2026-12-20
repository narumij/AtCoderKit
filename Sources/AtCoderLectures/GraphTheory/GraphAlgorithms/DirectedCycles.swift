extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 有向サイクルを始終点込みで一本返す。存在しなければ nil を返す。
  func cycle() -> [Int]? { directedTraversal(self, stopAtCycle: true).cycle }
}

func directedTraversal<G: OutgoingAdjacency & NeighborEnumeration<Int>>(
  _ graph: G, stopAtCycle: Bool
) -> (finished: [Int], cycle: [Int]?) {
  let rows = (0..<graph.vertexCount).map { Array(graph.neighbors(of: $0)) }
  var status = [Int](repeating: -1, count: rows.count)
  var next = [Int](repeating: 0, count: rows.count)
  var finished = [Int]()
  for s in rows.indices where status[s] == -1 {
    var path = [s]
    status[s] = 0
    while let v = path.last {
      if next[v] == rows[v].count {
        path.removeLast()
        status[v] = -2
        finished.append(v)
        continue
      }
      let u = rows[v][next[v]]
      next[v] += 1
      if status[u] == -1 {
        status[u] = path.count
        path.append(u)
      } else if stopAtCycle && status[u] >= 0 {
        return (finished, Array(path[status[u]...]) + [u])
      }
    }
  }
  return (finished, nil)
}
