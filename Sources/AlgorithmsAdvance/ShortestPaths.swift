import AlgorithmsExtra

/// 単位コストの辺をたどり、始点から終点への最短経路を隣接列の順で扱う。
/// 同じ頂点への平行辺も、元の隣接列の位置で区別する。
public struct ShortestPaths<Vertex: Hashable> {
  typealias Edge = (key: Int, child: Vertex, count: UInt)
  public let start: Vertex
  public let goal: Vertex
  public let distance: Int
  public let layers: [[Vertex]]
  let edges: [Vertex: [Edge]]
  private let total: UInt

  /// 経路数が Int を超える場合は nil。順位による復元は引き続き使える。
  public var count: Int? { Int(exactly: total) }

  /// 到達不能なら nil。各頂点の隣接列は一度だけ読む。
  public init?<Neighbors: Sequence>(
    from start: Vertex, to goal: Vertex, neighbors: (Vertex) -> Neighbors
  ) where Neighbors.Element == Vertex {
    var depth = [start: 0]
    var levels = [[start]]
    var forward: [Vertex: [Edge]] = [:]
    while depth[goal] == nil {
      let nextDepth = levels.count
      var next: [Vertex] = []
      for v in levels[nextDepth - 1] {
        var outgoing: [Edge] = []
        for (i, w) in neighbors(v).enumerated() {
          if depth[w] == nil {
            depth[w] = nextDepth
            next.append(w)
          }
          if depth[w] == nextDepth { outgoing.append((i, w, 0)) }
        }
        forward[v] = outgoing
      }
      guard !next.isEmpty else { return nil }
      levels.append(next)
    }

    // 終点を発見した段を最後まで処理してから、終点に届く枝だけを残す。
    let limit = UInt(Int.max) + 1
    var ways: [Vertex: UInt] = [goal: 1]
    for level in levels.dropLast().reversed() {
      for v in level {
        var sum: UInt = 0
        forward[v] = forward[v]!.compactMap { edge in
          guard let n = ways[edge.child] else { return nil }
          sum += Swift.min(limit - sum, n)
          return (edge.key, edge.child, n)
        }
        if sum > 0 { ways[v] = sum } else { forward[v] = nil }
      }
    }
    self.start = start
    self.goal = goal
    distance = levels.count - 1
    layers = levels.map { $0.filter { ways[$0] != nil } }
    edges = forward
    total = ways[start]!
  }

  /// 各段で選んだ辺の番号を返す。最短経路から外れた辺も番号に含める。
  public func choices(at rank: Int) -> [Int]? {
    CappedPaths<Vertex, Int>(
      root: start, endings: { $0 == goal ? 1 : 0 },
      branches: { v, _ in edges[v] ?? [] }
    ).unrank(rank)
  }

  public func path(at rank: Int = 0) -> [Vertex]? {
    guard let keys = choices(at: rank) else { return nil }
    var result = [start]
    for key in keys {
      let edge = edges[result.last!]!.first { $0.key == key }!
      result.append(edge.child)
    }
    return result
  }

  /// 経路数が Int に収まる場合は辺番号列から順位も引ける。
  public var ranking: RankedPaths<Vertex, Int>? {
    guard count != nil else { return nil }
    return RankedPaths(root: start, endings: { $0 == goal ? 1 : 0 }) { v in
      (edges[v] ?? []).map { ($0.key, $0.child, Int($0.count)) }
    }
  }
}
