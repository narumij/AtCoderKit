/// 有向非巡回グラフ。
struct DAG {
  /// 始点と終点の組から作る。閉路があれば nil を返す。
  init?(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }

  /// 閉路がないことを確認して作る。
  init?(_ graph: DirectedGraph) { fatalError() }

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

  /// 辞書順で最初のトポロジカル順序を返す。
  func lexicographicallyFirstTopologicalOrder() -> [Int] { fatalError() }

  /// 辺数が最大のパスを頂点列で一本返す。空なら空配列を返す。
  func longestPath() -> [Int] { fatalError() }

  /// 始点からの最大辺数を頂点ごとに返す。到達不能なら nil とする。
  func longestDistances(from start: Int) -> [Int?] { fatalError() }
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
