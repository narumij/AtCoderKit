import AtCoder

extension OutgoingAdjacency where Self: NeighborEnumeration<Int> {
  /// 強連結成分を縮約後のトポロジカル順に返す。
  func stronglyConnectedComponents() -> [[Int]] {
    guard vertexCount > 0 else { return [] }
    var graph = SCCGraph(vertexCount)
    for v in 0..<vertexCount {
      for u in neighbors(of: v) { graph.add_edge(v, u) }
    }
    return graph.scc()
  }
}
