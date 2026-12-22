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

    // (astra) 終点を発見した段を最後まで処理してから、終点に届く枝だけを残す。
    let limit = UInt(Int.max) + 1
    // (astra) 辺は必ず次の層に進む。件数は隣の層だけを参照し、復元に使う分は辺に残す。
    levels[levels.count - 1] = [goal]
    var ways: [Vertex: UInt] = [goal: 1]
    for i in levels.indices.dropLast().reversed() {
      var current: [Vertex: UInt] = [:]
      for v in levels[i] {
        let viable = forward[v]!.lazy.compactMap { edge -> Edge? in
          ways[edge.child].map { (edge.key, edge.child, $0) }
        }
        let (sum, outgoing) = viable.transduce(UInt.zero) { count, edge in
          (count + Swift.min(limit - count, edge.count), edge)
        }
        forward[v] = outgoing.isEmpty ? nil : outgoing
        if sum > 0 { current[v] = sum }
      }
      levels[i].removeAll { current[$0] == nil }
      ways = current
    }
    self.start = start
    self.goal = goal
    distance = levels.count - 1
    layers = levels
    edges = forward
    total = ways[start]!
  }

  private var paths: CappedPaths<Vertex, Int> {
    CappedPaths<Vertex, Int>(
      root: start, endings: { $0 == goal ? 1 : 0 },
      branches: { v, _ in edges[v] ?? [] }
    )
  }

  func containsRank(_ rank: Int) -> Bool {
    rank >= 0 && UInt(rank) < total
  }

  /// 元の隣接列での辺番号列から最短経路の順位を求める。総数が Int を超えても使える。
  /// 最短経路を表さない列や、順位が Int に収まらない場合は nil。
  public func rank(of choices: some Sequence<Int>) -> Int? {
    paths.firstRank(of: choices)
  }

  /// 各段で選んだ辺の番号を返す。最短経路から外れた辺も番号に含める。
  public func choices(at rank: Int) -> [Int]? {
    guard containsRank(rank) else { return nil }
    return paths.unrank(rank)
  }

  /// 選んだ辺の行き先を始点から順に記録する。
  public func path(at rank: Int = 0) -> [Vertex]? {
    guard containsRank(rank) else { return nil }
    return paths.unrank(rank, startingWith: [start]) { $0.child }
  }

  /// 経路数が Int に収まる場合は辺番号列から順位も引ける。
  public var ranking: RankedPaths<Vertex, Int>? {
    guard count != nil else { return nil }
    return RankedPaths(root: start, endings: { $0 == goal ? 1 : 0 }) { v in
      (edges[v] ?? []).map { ($0.key, $0.child, Int($0.count)) }
    }
  }
}
