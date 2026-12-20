/// 隣接リスト。頂点番号を行の添字とし、孤立点にも空の行を用意する。
struct AdjacencyList {
  /// 有向なら出辺ごとに終点を、無向なら両端の行に相手を同じ本数ずつ入れる。無向ループは二度入れる。
  init(_ rows: [[Int]]) { fatalError() }
}

/// 重み付き隣接リスト。各行の並び方は AdjacencyList と同じ。
struct WeightedAdjacencyList<Weight> {
  /// 各行に隣接先と重みの組を並べる。無向なら両方向で重みも揃える。
  init(_ rows: [[(Int, Weight)]]) { fatalError() }
}

extension WeightedAdjacencyList: WeightedNeighborEnumeration {
  var vertexCount: Int { fatalError() }

  /// 指定した頂点の行を入力順に返す。
  func neighbors(of vertex: Int) -> [(Int, Weight)] { fatalError() }
}

extension AdjacencyList: GraphRepresentation, NeighborEnumeration {
  var vertexCount: Int { fatalError() }

  /// 指定した頂点の行を入力順に返す。
  func neighbors(of vertex: Int) -> [Int] { fatalError() }
}
