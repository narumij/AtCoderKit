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
