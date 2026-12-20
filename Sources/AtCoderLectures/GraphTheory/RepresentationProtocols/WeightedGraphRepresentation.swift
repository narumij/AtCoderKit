/// 重み付きグラフの表現。頂点番号は 0..<vertexCount とする。
public protocol WeightedGraphRepresentation<Weight> {
  associatedtype Weight

  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { get }
}

/// 各辺を一度ずつ列挙できる表現。多重辺は一本ずつ区別する。
public protocol WeightedEdgeEnumeration<Weight>: WeightedGraphRepresentation {
  associatedtype Edges: Sequence where Edges.Element == (Int, Int, Weight)

  /// 無向辺もループも一本として数える。
  var edgeCount: Int { get }

  /// 両端と重みの組を返す。有向辺では始点、終点の順とする。
  var edges: Edges { get }
}

/// 指定した頂点から一歩で進める辺を列挙できる表現。
public protocol WeightedNeighborEnumeration<Weight>: WeightedGraphRepresentation {
  associatedtype Neighbors: Sequence where Neighbors.Element == (Int, Weight)

  /// 行き先と重みを辺ごとに返す。多重辺はまとめない。
  func neighbors(of vertex: Int) -> Neighbors
}

/// 順序付き頂点対ごとに重みが高々一つ決まる表現。
public protocol EdgeWeightLookup<Weight>: WeightedGraphRepresentation {
  /// 辺がなければ nil を返す。重み 0 の辺と区別する。
  func weight(from u: Int, to v: Int) -> Weight?
}
