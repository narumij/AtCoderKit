/// 有向サイクルを持たないグラフ。適合する型が構築時に非巡回性を保証する。
protocol DAGProtocol: DirectedGraphProtocol {
  /// 閉路がないため、必ず全頂点の順序を返せる。
  func topologicalOrder() -> [Int]
}

extension DAGProtocol where Self: NeighborEnumeration<Int> {
  /// 辞書順で最初のトポロジカル順序を返す。
  func lexicographicallyFirstTopologicalOrder() -> [Int] { fatalError() }

  /// 辺数が最大のパスを頂点列で一本返す。空なら空配列を返す。
  func longestPath() -> [Int] { fatalError() }

  /// 始点からの最大辺数を頂点ごとに返す。到達不能なら nil とする。
  func longestDistances(from start: Int) -> [Int?] { fatalError() }
}

extension DAG: DAGProtocol, NeighborEnumeration {
  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { fatalError() }

  /// 出辺の終点を辺ごとに返す。
  func neighbors(of vertex: Int) -> [Int] { successors(of: vertex) }
}
