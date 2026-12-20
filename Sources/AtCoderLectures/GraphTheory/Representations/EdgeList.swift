/// 辺リスト。頂点数には孤立点も含め、配列の添字を辺番号とする。
struct EdgeList {
  /// 有向なら始点と終点、無向なら両端の組を一辺につき一つ並べる。
  init(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }
}

/// 重み付き辺リスト。重みの比較や加算ができるかは使う側で決める。
struct WeightedEdgeList<Weight> {
  /// 各辺の両端と重みを入力順に並べる。
  init(vertexCount: Int, edges: [(Int, Int, Weight)]) { fatalError() }
}

extension WeightedEdgeList: WeightedEdgeEnumeration {
  var vertexCount: Int { fatalError() }
  var edgeCount: Int { fatalError() }
  var edges: [(Int, Int, Weight)] { fatalError() }
}

extension EdgeList: EdgeEnumeration {
  var vertexCount: Int { fatalError() }
  var edgeCount: Int { fatalError() }
  var edges: [(Int, Int)] { fatalError() }
}
