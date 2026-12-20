// §3・5・9 有向グラフ
struct DirectedGraph {
  /// 各辺を始点と終点の順に読み取り、多重辺とループを残す。
  init(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }

  /// 有向サイクルがないかを返す。
  var isDAG: Bool { fatalError() }

  /// すべての頂点の出次数が 1 かを返す。
  var isFunctional: Bool { fatalError() }

  /// 指定した頂点に入る辺の数を返す。
  func inDegree(of vertex: Int) -> Int { fatalError() }

  /// 指定した頂点から出る辺の数を返す。
  func outDegree(of vertex: Int) -> Int { fatalError() }

  /// 入ってくる辺の始点を辺ごとに入力順で返す。
  func predecessors(of vertex: Int) -> [Int] { fatalError() }

  /// 出ていく辺の終点を辺ごとに入力順で返す。
  func successors(of vertex: Int) -> [Int] { fatalError() }

  /// 互いに行き来できる頂点を強連結成分ごとにまとめる。
  func stronglyConnectedComponents() -> [[Int]] { fatalError() }

  /// 各辺の始点が終点より前に来る頂点列を一つ返す。閉路があれば nil を返す。
  func topologicalOrder() -> [Int]? { fatalError() }
}

/// 有向辺をたどる探索と強連結成分の利用。
extension DirectedGraph {
  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { fatalError() }

  /// 有向辺の総数を返す。
  var edgeCount: Int { fatalError() }

  /// 辺の向きに沿った最小辺数と経路を求める。
  func bfs(from start: Int) -> BFSResult { fatalError() }

  /// すべての辺の向きを反転する。
  func reversed() -> Self { fatalError() }

  /// 有向サイクルを始終点込みで一本返す。存在しなければ nil を返す。
  func cycle() -> [Int]? { fatalError() }

  /// 有向サイクルがなければ DAG として返す。
  func asDAG() -> DAG? { fatalError() }

  /// 強連結成分を一頂点に縮約し、元の頂点から縮約後の頂点への対応も返す。
  func condensation() -> (graph: DAG, componentOf: [Int]) { fatalError() }

  /// 各頂点の出次数が 1 なら遷移先配列のグラフとして返す。
  func asFunctionalGraph() -> FunctionalGraph? { fatalError() }
}

// MARK: - 表現からの構築

extension DirectedGraph {
  /// 有向辺として読む。
  init(from edges: EdgeList) { fatalError() }

  /// 有向辺として読む。
  init(from list: AdjacencyList) { fatalError() }

  /// 有向辺として読む。
  init(from matrix: AdjacencyMatrix) { fatalError() }

  /// 有向辺として読む。
  init(from next: SuccessorArray) { fatalError() }
}
