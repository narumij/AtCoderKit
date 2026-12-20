extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 強連結成分を一頂点に縮約し、元の頂点から縮約後の頂点への対応も返す。
  public func condensation() -> (graph: DAG, componentOf: [Int]) {
    let groups = stronglyConnectedComponents()
    var ids = Array(repeating: 0, count: vertexCount)
    for (i, group) in groups.enumerated() { for v in group { ids[v] = i } }
    var rows = [[Int]](repeating: [], count: groups.count)
    var lastSource = [Int](repeating: -1, count: groups.count)
    for (i, group) in groups.enumerated() {
      for v in group {
        for u in neighbors(of: v) where i != ids[u] && lastSource[ids[u]] != i {
          lastSource[ids[u]] = i
          rows[i].append(ids[u])
        }
      }
    }
    return (DAG(topologicallyOrderedRows: rows), ids)
  }
}
