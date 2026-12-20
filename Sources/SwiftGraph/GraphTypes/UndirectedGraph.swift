// https://info.atcoder.jp/entry/algorithm_lectures/graph_terms
// §3–7 無向グラフ。頂点は 0..<vertexCount、辺番号は入力配列の添字。
struct UndirectedGraph {
  /// 孤立点、多重辺、ループを残して無向グラフを作る。
  init(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }

  // MARK: - 3. 頂点と辺

  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { fatalError() }

  /// 同じ端点を持つ辺も別々に数えた辺数を返す。
  var edgeCount: Int { fatalError() }

  /// ループも多重辺もないかを返す。
  var isSimple: Bool { fatalError() }

  /// 指定した辺の両端を入力順に返す。
  func endpoints(of edge: Int) -> (Int, Int) { fatalError() }

  /// 頂点に接続する辺番号を入力順に返す。ループは一度だけ返す。
  func incidentEdges(of vertex: Int) -> [Int] { fatalError() }

  /// 二頂点を結ぶ辺番号をすべて返す。
  func edges(between u: Int, and v: Int) -> [Int] { fatalError() }

  /// 隣接先を入力順に返す。多重辺は辺ごとに、ループは二度数える。
  func neighbors(of vertex: Int) -> [Int] { fatalError() }

  /// 指定した頂点の次数を返す。ループは二度数える。
  func degree(of vertex: Int) -> Int { fatalError() }

  /// 指定した頂点を配列順に 0 から振り直し、両端が残る辺を入力順に残す。
  func inducedSubgraph(on distinctVertices: [Int]) -> Self { fatalError() }

  // MARK: - 4. ウォーク

  /// 始点から指定順に辺をたどれるなら、始点を含む頂点列を返す。
  func walk(from start: Int, edges: [Int]) -> [Int]? { fatalError() }

  /// 同じ頂点を二度通らずに指定順に辺をたどれるかを返す。
  func isPath(from start: Int, edges: [Int]) -> Bool { fatalError() }

  /// 一辺以上を通り、辺と始終点以外の頂点を重複せずに始点へ戻るかを返す。
  func isCycle(from start: Int, edges: [Int]) -> Bool { fatalError() }

  // MARK: - 5. 連結性

  /// 全頂点がつながっているかを返す。
  var isConnected: Bool { fatalError() }

  /// 孤立点を含め、連結成分ごとに頂点をまとめる。
  func connectedComponents() -> [[Int]] { fatalError() }

  /// 一本だけ取り除くと連結成分が増える辺の番号を返す。
  func bridges() -> [Int] { fatalError() }

  /// 一つだけ取り除くと連結成分が増える頂点を返す。
  func articulationPoints() -> [Int] { fatalError() }

  // MARK: - 6. 無向グラフの種類

  /// 連結でサイクルがないかを返す。
  var isTree: Bool { fatalError() }

  /// どの連結成分にもサイクルがないかを返す。
  var isForest: Bool { fatalError() }

  /// すべての辺が異なる二組の間を結ぶように頂点を分けられるかを返す。
  var isBipartite: Bool { fatalError() }

  /// 二部グラフなら二組の頂点を返す。分けられなければ nil を返す。
  func bipartition() -> (left: [Int], right: [Int])? { fatalError() }

  // MARK: - 7. 頂点集合と辺集合

  /// 選んだ頂点を両端とする辺がループも含めて一本もないかを返す。
  func isIndependentSet(_ vertices: Set<Int>) -> Bool { fatalError() }

  /// 選んだ異なる二頂点がどの組でも隣接しているかを返す。
  func isClique(_ vertices: Set<Int>) -> Bool { fatalError() }

  /// すべての辺の少なくとも一端が選んだ頂点に含まれるかを返す。
  func isVertexCover(_ vertices: Set<Int>) -> Bool { fatalError() }

  /// 選んだ辺がループを含まず、互いに端点を共有しないかを返す。
  func isMatching(edges: Set<Int>) -> Bool { fatalError() }
}

/// 隣接リストを取り出さずに使う探索と分類。
extension UndirectedGraph {
  /// 始点からの最小辺数と経路を求める。
  func bfs(from start: Int) -> BFSResult { fatalError() }

  /// 深さ優先でパスを一本探す。到達不能なら nil を返す。
  func dfsPath(from start: Int, to goal: Int) -> [Int]? { fatalError() }

  /// 二部グラフにできない場合に奇サイクルを始終点込みで一本返す。それ以外は nil を返す。
  func oddCycle() -> [Int]? { fatalError() }

  /// 二組に分けられれば左右別の番号で扱う二部グラフを返す。
  func asBipartiteGraph() -> BipartiteGraph? { fatalError() }

  /// 木なら根を指定しない木として返す。
  func asTree() -> Tree? { fatalError() }

  /// 単純グラフで、異なる二頂点間の辺の有無を反転する。
  func complement() -> UndirectedGraph { fatalError() }
}

// MARK: - 表現からの構築

extension UndirectedGraph {
  /// 無向辺として読む。
  init(from edges: EdgeList) { fatalError() }

  /// 無向辺として読む。
  init(from list: AdjacencyList) { fatalError() }

  /// 無向辺として読む。
  init(from matrix: AdjacencyMatrix) { fatalError() }
}
