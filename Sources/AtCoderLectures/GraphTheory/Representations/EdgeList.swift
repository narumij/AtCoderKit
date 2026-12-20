/// 辺リスト。頂点数には孤立点も含め、配列の添字を辺番号とする。
struct EdgeList {
  let vertexCount: Int
  let edges: [(Int, Int)]

  /// 有向なら始点と終点、無向なら両端の組を一辺につき一つ並べる。
  init(vertexCount: Int, edges: [(Int, Int)]) {
    precondition(
      vertexCount >= 0
        && edges.allSatisfy { (0..<vertexCount).contains($0.0) && (0..<vertexCount).contains($0.1) }
    )
    self.vertexCount = vertexCount
    self.edges = edges
  }
}

/// 重み付き辺リスト。重みの比較や加算ができるかは使う側で決める。
public struct WeightedEdgeList<Weight> {
  public let vertexCount: Int
  let edges: [(Int, Int, Weight)]
  /// 各辺の両端と重みを入力順に並べる。
  init(vertexCount: Int, edges: [(Int, Int, Weight)]) {
    precondition(
      vertexCount >= 0
        && edges.allSatisfy { (0..<vertexCount).contains($0.0) && (0..<vertexCount).contains($0.1) }
    )
    self.vertexCount = vertexCount
    self.edges = edges
  }
}

extension WeightedEdgeList: WeightedEdgeEnumeration {

  var edgeCount: Int { edges.count }

}

extension EdgeList: EdgeEnumeration {

  var edgeCount: Int { edges.count }

}
