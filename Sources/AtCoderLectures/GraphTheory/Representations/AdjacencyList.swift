/// 隣接リスト。頂点番号を行の添字とし、孤立点にも空の行を用意する。
public struct AdjacencyList {
  public let rows: [[Int]]

  /// 有向なら出辺ごとに終点を、無向なら両端の行に相手を同じ本数ずつ入れる。無向ループは二度入れる。
  public init(_ rows: [[Int]]) {
    precondition(rows.allSatisfy { $0.allSatisfy(rows.indices.contains) })
    self.rows = rows
  }
}

/// 重み付き隣接リスト。各行の並び方は AdjacencyList と同じ。
public struct WeightedAdjacencyList<Weight> {
  public let rows: [[(Int, Weight)]]
  /// 各行に隣接先と重みの組を並べる。無向なら両方向で重みも揃える。
  public init(_ rows: [[(Int, Weight)]]) {
    precondition(rows.allSatisfy { $0.allSatisfy { rows.indices.contains($0.0) } })
    self.rows = rows
  }
}

extension WeightedAdjacencyList: WeightedNeighborEnumeration {
  public var vertexCount: Int { rows.count }

  /// 指定した頂点の行を入力順に返す。
  public func neighbors(of vertex: Int) -> [(Int, Weight)] { rows[vertex] }
}

extension AdjacencyList: GraphRepresentation, NeighborEnumeration {
  public var vertexCount: Int { rows.count }

  /// 指定した頂点の行を入力順に返す。
  public func neighbors(of vertex: Int) -> [Int] { rows[vertex] }
}
