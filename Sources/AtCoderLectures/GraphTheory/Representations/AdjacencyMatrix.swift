/// 隣接行列。行から列への辺の本数を表す正方行列。
public struct AdjacencyMatrix {
  public let counts: [[Int]]

  /// 無向なら対称行列を使い、対角成分にはループの本数を入れる。
  public init(counts: [[Int]]) {
    precondition(counts.allSatisfy { $0.count == counts.count && $0.allSatisfy { $0 >= 0 } })
    self.counts = counts
  }

  /// 辺の有無だけを指定する。true は一本とみなす。
  public init(_ present: [[Bool]]) { self.init(counts: present.map { $0.map { $0 ? 1 : 0 } }) }
}

/// 重み付き隣接行列。各組につき一本までの辺を表す。
public struct WeightedAdjacencyMatrix<Weight> {
  public let weights: [[Weight?]]
  /// 辺がなければ nil を置く。重み 0 の辺と区別し、無向なら対称行列を使う。
  public init(_ weights: [[Weight?]]) {
    precondition(weights.allSatisfy { $0.count == weights.count })
    self.weights = weights
  }
}

extension WeightedAdjacencyMatrix: WeightedNeighborEnumeration, EdgeWeightLookup {
  public var vertexCount: Int { weights.count }

  /// 一行を列番号順に走査し、辺がある列と重みを返す。時間計算量は O(V)。
  public func neighbors(of vertex: Int) -> [(Int, Weight)] {
    weights[vertex].enumerated().compactMap { i, w in w.map { (i, $0) } }
  }

  /// 行と列を指定して重みを読む。時間計算量は O(1)。
  public func weight(from u: Int, to v: Int) -> Weight? { weights[u][v] }
}

extension AdjacencyMatrix: EdgeLookup, NeighborEnumeration {
  public var vertexCount: Int { counts.count }

  /// 指定した行の列番号を、各列の本数だけ繰り返して返す。
  public func neighbors(of vertex: Int) -> [Int] {
    counts[vertex].enumerated().flatMap { i, n in repeatElement(i, count: n) }
  }

  public func hasEdge(from u: Int, to v: Int) -> Bool { counts[u][v] > 0 }

  public func multiplicity(from u: Int, to v: Int) -> Int { counts[u][v] }
}
