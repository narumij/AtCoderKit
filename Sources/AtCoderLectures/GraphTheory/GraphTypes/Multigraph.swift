/// 無向多重グラフ。辺番号は入力順で、ループも一本の辺とする。
struct Multigraph {
  /// 同じ二頂点を結ぶ辺を区別して作る。
  init(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }

  /// 二頂点を結ぶ辺数を返す。同じ頂点ならループの本数を返す。
  func multiplicity(between u: Int, and v: Int) -> Int { fatalError() }

  /// 二頂点を結ぶ辺番号をすべて返す。
  func edges(between u: Int, and v: Int) -> [Int] { fatalError() }

  /// ループを二度数えた次数を返す。
  func degree(of vertex: Int) -> Int { fatalError() }

  /// 一本取り除くと連結成分が増える辺の番号を返す。
  func bridges() -> [Int] { fatalError() }

  /// 始点から全辺を一度ずつ通る辺番号列を返す。存在しなければ nil を返す。
  func eulerTrail(from start: Int) -> [Int]? { fatalError() }

  /// ループを除き、同じ端点の辺を一本にまとめる。
  func simplified() -> UndirectedGraph<EdgeList> { fatalError() }
}

// MARK: - 表現からの構築

extension Multigraph {
  /// 無向辺として読む。
  init(from edges: EdgeList) { fatalError() }

  /// 無向辺として読む。
  init(from list: AdjacencyList) { fatalError() }

  /// 無向辺として読む。
  init(from matrix: AdjacencyMatrix) { fatalError() }
}

extension Multigraph: UndirectedGraphProtocol {
  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { fatalError() }
}
