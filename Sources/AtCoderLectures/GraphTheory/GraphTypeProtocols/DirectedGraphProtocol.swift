/// 頂点番号は 0..<vertexCount。隣接先を列挙する場合は出辺の終点を返す。
protocol DirectedGraphProtocol: GraphRepresentation {}

extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 強連結成分を一頂点に縮約し、元の頂点から縮約後の頂点への対応も返す。
  func condensation() -> (graph: DAG, componentOf: [Int]) { fatalError() }
}

// SCC と BFS は GraphRepresentation と NeighborEnumeration の既存の操作を使える。
extension DirectedGraph: DirectedGraphProtocol, NeighborEnumeration {
  /// 出辺の終点を辺ごとに返す。
  func neighbors(of vertex: Int) -> [Int] { successors(of: vertex) }
}
