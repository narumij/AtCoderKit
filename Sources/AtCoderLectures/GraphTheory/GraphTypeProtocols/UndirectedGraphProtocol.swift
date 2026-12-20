/// 辺を両方向にたどれる無向グラフ。ループや多重辺も許す。
protocol UndirectedGraphProtocol: GraphRepresentation {}

extension UndirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 全頂点がつながっているかを返す。
  var isConnected: Bool { fatalError() }

  /// 孤立点を含め、連結成分ごとに頂点をまとめる。
  func connectedComponents() -> [[Int]] { fatalError() }
}

extension UndirectedGraph: UndirectedGraphProtocol, NeighborEnumeration {}

extension CompleteGraph: UndirectedGraphProtocol, NeighborEnumeration {
  /// 完全グラフの頂点数を返す。
  var vertexCount: Int { fatalError() }
}

extension Multigraph: UndirectedGraphProtocol {
  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { fatalError() }
}
