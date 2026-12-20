/// 二部グラフ。左右の頂点番号はそれぞれ 0 から始める。
struct BipartiteGraph {
  /// 左右の頂点数と、左から右への組で作る。
  init(left: Int, right: Int, edges: [(Int, Int)]) { fatalError() }

  /// 各成分を二色に塗り分ける。奇サイクルがあれば nil を返す。
  init?<R>(_ graph: UndirectedGraph<R>) { fatalError() }

  /// 左の番号に対応する元の頂点番号を返す。直接構築した場合は左の番号を使う。
  var leftVertices: [Int] { fatalError() }

  /// 右の番号に対応する元の頂点番号を返す。直接構築した場合は右の番号を使う。
  var rightVertices: [Int] { fatalError() }

  /// 左の頂点に隣接する右の頂点を返す。
  func neighbors(ofLeft vertex: Int) -> [Int] { fatalError() }

  /// 右の頂点に隣接する左の頂点を返す。
  func neighbors(ofRight vertex: Int) -> [Int] { fatalError() }

  // MARK: - マッチングと被覆

  /// 端点を共有しない組を最大個数選ぶ。
  func maximumMatching() -> [(left: Int, right: Int)] { fatalError() }

  /// すべての辺を覆う最小個数の頂点を左右に分けて返す。
  func minimumVertexCover() -> (left: [Int], right: [Int]) { fatalError() }

  /// 互いに隣接しない最大個数の頂点を左右に分けて返す。
  func maximumIndependentSet() -> (left: [Int], right: [Int]) { fatalError() }
}

// MARK: - 表現からの構築

extension BipartiteGraph {
  /// 無向辺として読み、二色に塗り分けられなければ nil を返す。
  init?(from edges: EdgeList) { fatalError() }

  /// 無向辺として読み、二色に塗り分けられなければ nil を返す。
  init?(from list: AdjacencyList) { fatalError() }

  /// 無向辺として読み、二色に塗り分けられなければ nil を返す。
  init?(from matrix: AdjacencyMatrix) { fatalError() }
}
