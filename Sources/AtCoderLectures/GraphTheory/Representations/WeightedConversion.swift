extension WeightedEdgeList {
  public func adjacency(directed: Bool) -> WeightedAdjacencyList<Weight> {
    var rows = [[(Int, Weight)]](repeating: [], count: vertexCount)
    for (u, v, w) in edges {
      rows[u].append((v, w))
      if !directed { rows[v].append((u, w)) }
    }
    return WeightedAdjacencyList(rows)
  }
}
extension WeightedAdjacencyList {
  // 無向の対称な行では、番号の小さい端点側だけを採番する。ループは二つで一本。
  public var undirectedEdges: [(Int, Int, Weight)] {
    var edges = [(Int, Int, Weight)]()
    for u in rows.indices {
      var loop = false
      for (v, w) in rows[u] where u <= v {
        if u == v {
          loop.toggle()
          if !loop { continue }
        }
        edges.append((u, v, w))
      }
      precondition(!loop)
    }
    return edges
  }
  public func transpose() -> Self {
    var result = [[(Int, Weight)]](repeating: [], count: vertexCount)
    for u in rows.indices { for (v, w) in rows[u] { result[v].append((u, w)) } }
    return Self(result)
  }
}
extension WeightedAdjacencyMatrix {
  public func adjacency(directed: Bool) -> WeightedAdjacencyList<Weight> {
    WeightedAdjacencyList(
      weights.indices.map { u in
        var row = neighbors(of: u)
        if !directed, let w = weights[u][u] { row.append((u, w)) }
        return row
      })
  }
}
