/// 頂点番号が 0..<vertexCount のグラフ表現。
@usableFromInline
protocol GraphRepresentation {
  /// 孤立点を含む頂点数を返す。
  var vertexCount: Int { get }
}

/// 各辺を一度ずつ列挙できる表現。多重辺は一本ずつ区別する。
protocol EdgeEnumeration: GraphRepresentation {
  associatedtype Edges: Sequence where Edges.Element == (Int, Int)

  /// 無向辺もループも一本として数える。
  var edgeCount: Int { get }

  /// 両端の組を返す。有向辺では始点、終点の順とする。
  var edges: Edges { get }
}

/// 一歩で進める頂点を列挙できる表現。状態空間の大きさは問わない。
@usableFromInline
protocol NeighborEnumeration<Vertex> {
  associatedtype Vertex
  associatedtype Neighbors: Sequence where Neighbors.Element == Vertex

  /// 指定した頂点から一歩で進める先を返す。
  func neighbors(of vertex: Vertex) -> Neighbors
}

/// 隣接先を出辺の終点として扱える表現。無向と確定した型には付けない。
@usableFromInline
protocol OutgoingAdjacency: GraphRepresentation {}

/// 二頂点を指定して辺を調べられる表現。
protocol EdgeLookup: GraphRepresentation {
  /// u から v への辺が一本以上あるかを返す。
  func hasEdge(from u: Int, to v: Int) -> Bool

  /// u から v への辺数を返す。対角成分はループの本数とする。
  func multiplicity(from u: Int, to v: Int) -> Int
}

/// 根付き木の親を直接参照できる表現。
protocol ParentLookup: GraphRepresentation {
  /// 親の頂点番号を返す。根だけは nil を返す。
  func parent(of vertex: Int) -> Int?
}

/// 各頂点の遷移先が一つに決まる表現。
@usableFromInline
protocol SuccessorLookup: GraphRepresentation {
  /// 一歩進んだ先を返す。
  func successor(of vertex: Int) -> Int
}

/// 各頂点の子を決まった順で列挙できる表現。親へ戻る辺は含めない。
protocol ChildEnumeration: GraphRepresentation {
  associatedtype Children: Sequence where Children.Element == Int

  /// 指定した頂点の直属の子を順に返す。
  func children(of vertex: Int) -> Children
}
