@inlinable
func breadthFirst<G: GraphRepresentation & NeighborEnumeration<Int>>(
  _ g: G, _ start: Int, onShortestEdge: (Int, Int) -> Void = { _, _ in }
)
  -> (result: BFSResult, order: [Int])
{
  var d = [Int?](repeating: nil, count: g.vertexCount)
  var parent = d
  var q = [start]
  var i = 0
  d[start] = 0
  while i < q.count {
    let v = q[i]
    i += 1
    let next = d[v]! + 1
    for u in g.neighbors(of: v) {
      if d[u] == nil {
        d[u] = next
        parent[u] = v
        q.append(u)
      }
      if d[u] == next { onShortestEdge(v, u) }
    }
  }
  return (BFSResult(distances: d, parents: parent), q)
}

func depthFirstPath(_ rows: [[Int]], _ s: Int, _ t: Int) -> [Int]? {
  var path = [s]
  var seen: Set<Int> = [s]
  var index = [Int](repeating: 0, count: rows.count)
  while let v = path.last {
    if v == t { return path }
    if index[v] == rows[v].count {
      path.removeLast()
      continue
    }
    let u = rows[v][index[v]]
    index[v] += 1
    if seen.insert(u).inserted { path.append(u) }
  }
  return nil
}

extension NeighborEnumeration where Vertex: Hashable {
  func searchPath(from start: Vertex, until goal: (Vertex) -> Bool) -> [Vertex]? {
    var q = [start]
    var parent = [start: start]
    var i = 0
    while i < q.count {
      let v = q[i]
      i += 1
      if goal(v) {
        var path = [v]
        while path.last! != start { path.append(parent[path.last!]!) }
        return path.reversed()
      }
      for u in neighbors(of: v) where parent.index(forKey: u) == nil {
        parent[u] = v
        q.append(u)
      }
    }
    return nil
  }
}

func components<V: Hashable, N: Sequence<V>>(_ vertices: some Sequence<V>, _ neighbors: (V) -> N)
  -> [[V]]
{
  var seen = Set<V>()
  var result = [[V]]()
  for s in vertices where seen.insert(s).inserted {
    var q = [s]
    var i = 0
    while i < q.count {
      for v in neighbors(q[i]) where seen.insert(v).inserted { q.append(v) }
      i += 1
    }
    result.append(q)
  }
  return result
}
