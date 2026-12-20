/// 有向非巡回グラフ。
struct DAG {
  /// 始点と終点の組から作る。閉路があれば nil を返す。
  init?(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }

  /// 閉路がないことを確認して作る。
  init?<R>(_ graph: DirectedGraph<R>) { fatalError() }

  /// 入次数が 0 の頂点を返す。
  var sources: [Int] { fatalError() }

  /// 出次数が 0 の頂点を返す。
  var sinks: [Int] { fatalError() }

  /// 直前の頂点を辺ごとに返す。
  func predecessors(of vertex: Int) -> [Int] { fatalError() }

  /// 直後の頂点を辺ごとに返す。
  func successors(of vertex: Int) -> [Int] { fatalError() }

  /// 各辺の始点が終点より先に来る頂点列を一つ返す。
  func topologicalOrder() -> [Int] { fatalError() }

}

// MARK: - 表現からの構築

extension DAG {
  /// 有向辺として読み、閉路があれば nil を返す。
  init?(from edges: EdgeList) { fatalError() }

  /// 有向辺として読み、閉路があれば nil を返す。
  init?(from list: AdjacencyList) { fatalError() }

  /// 有向辺として読み、閉路があれば nil を返す。
  init?(from matrix: AdjacencyMatrix) { fatalError() }
}

extension DAG: DAGProtocol, NeighborEnumeration {
  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { fatalError() }

  /// 出辺の終点を辺ごとに返す。
  func neighbors(of vertex: Int) -> [Int] { successors(of: vertex) }
}
