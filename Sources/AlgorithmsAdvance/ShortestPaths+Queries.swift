import AlgorithmsExtra

extension ShortestPaths {
  /// すべての最短経路が通る頂点を始点から順に返す。始点と終点を含む。
  public var mandatoryVertices: [Vertex] {
    layers.compactMap { $0.count == 1 ? $0[0] : nil }
  }

  /// 最短経路だけを対象に、辺の得点の合計を最大化または最小化する。
  /// score の引数は出発頂点、元の隣接列での辺番号、到着頂点。順位は同点内で数える。
  public func optimalPath<Score: AdditiveArithmetic>(
    at rank: Int = 0, by better: (Score, Score) -> Bool,
    score: @escaping (Vertex, Int, Vertex) -> Score
  ) throws -> (score: Score, vertices: [Vertex], choices: [Int])? {
    let best = try (0..<distance).optimalChoices(start, { v, _ in
      (edges[v] ?? []).map { ($0.child, score(v, $0.key, $0.child)) }
    }, at: rank, by: better)
    guard let best else { return nil }
    // 局所番号で辺を選び、枝刈り前の辺番号を出力する。
    let (vertices, keys) = best.choices.transduce([start]) { vertices, i in
      let edge = edges[vertices.last!]![i]
      vertices.append(edge.child)
      return edge.key
    }
    return (best.score, vertices, keys)
  }
}
