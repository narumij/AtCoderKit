extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 互いに行き来できる頂点を強連結成分ごとにまとめる。
  func stronglyConnectedComponents() -> [[Int]] { sccGroups(self) }
}

func sccGroups<G: OutgoingAdjacency & NeighborEnumeration<Int>>(_ graph: G) -> [[Int]] {
  let order = directedTraversal(graph, stopAtCycle: false).finished
  var back = [[Int]](repeating: [], count: graph.vertexCount)
  for v in back.indices { for u in graph.neighbors(of: v) { back[u].append(v) } }
  return components(order.reversed()) { back[$0] }
}
