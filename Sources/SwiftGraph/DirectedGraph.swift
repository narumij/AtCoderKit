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
