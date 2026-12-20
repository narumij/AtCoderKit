/// 隣接行列。行から列への辺の本数を表す正方行列。
struct AdjacencyMatrix {
  /// 無向なら対称行列を使い、対角成分にはループの本数を入れる。
  init(counts: [[Int]]) { fatalError() }

  /// 辺の有無だけを指定する。true は一本とみなす。
  init(_ present: [[Bool]]) { fatalError() }
}

/// 重み付き隣接行列。各組につき一本までの辺を表す。
struct WeightedAdjacencyMatrix<Weight> {
  /// 辺がなければ nil を置く。重み 0 の辺と区別し、無向なら対称行列を使う。
  init(_ weights: [[Weight?]]) { fatalError() }
}

extension WeightedAdjacencyMatrix: WeightedNeighborEnumeration, EdgeWeightLookup {
  var vertexCount: Int { fatalError() }

  /// 一行を列番号順に走査し、辺がある列と重みを返す。時間計算量は O(V)。
  func neighbors(of vertex: Int) -> [(Int, Weight)] { fatalError() }

  /// 行と列を指定して重みを読む。時間計算量は O(1)。
  func weight(from u: Int, to v: Int) -> Weight? { fatalError() }
}

extension AdjacencyMatrix: EdgeLookup, NeighborEnumeration {
  var vertexCount: Int { fatalError() }

  /// 指定した行の列番号を、各列の本数だけ繰り返して返す。
  func neighbors(of vertex: Int) -> [Int] { fatalError() }

  func hasEdge(from u: Int, to v: Int) -> Bool { fatalError() }

  func multiplicity(from u: Int, to v: Int) -> Int { fatalError() }
}
