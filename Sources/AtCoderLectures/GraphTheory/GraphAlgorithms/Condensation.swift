extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 強連結成分を一頂点に縮約し、元の頂点から縮約後の頂点への対応も返す。
  func condensation() -> (graph: DAG, componentOf: [Int]) {
    let groups = stronglyConnectedComponents()
    var ids = Array(repeating: 0, count: vertexCount)
    for (i, group) in groups.enumerated() { for v in group { ids[v] = i } }
    var edges = [(Int, Int)]()
    for (i, group) in groups.enumerated() {
      var seen = Set<Int>()
      for v in group {
        for u in neighbors(of: v) where i != ids[u] && seen.insert(ids[u]).inserted {
          edges.append((i, ids[u]))
        }
      }
    }
    return (DAG(vertexCount: groups.count, edges: edges)!, ids)
  }
}
