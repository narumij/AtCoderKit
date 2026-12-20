/// 異なる二頂点が必ず一本の辺で結ばれる無向完全グラフ。
struct CompleteGraph {
  /// 辺を列挙せず頂点数だけで指定する。
  init(vertexCount: Int) { fatalError() }

  /// 順序を無視した異なる二頂点の組の数を返す。
  var edgeCount: Int { fatalError() }

  /// 自身を除くすべての頂点を返す。
  func neighbors(of vertex: Int) -> [Int] { fatalError() }

  /// 対称な重み関数を使い、最小全域木の辺を返す。
  func minimumSpanningTree<Weight: Comparable>(weight: (Int, Int) -> Weight) -> [(Int, Int)] { fatalError() }

  /// 最小色数で辺を塗り分け、同じ色の辺をまとめて返す。
  func edgeColoring() -> [[(Int, Int)]] { fatalError() }
}

extension CompleteGraph: UndirectedGraphProtocol, NeighborEnumeration {
  /// 完全グラフの頂点数を返す。
  var vertexCount: Int { fatalError() }
}
