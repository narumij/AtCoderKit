/// 各頂点に到達する異なる始点を、距離の短い順に最大 k 個返す。同距離なら始点の順。
/// 単位コストで、どの始点から来ても同じ頂点から同じ辺をたどれる場合に使う。
/// 各頂点を最大 k 回展開する。到達不能な頂点は辞書に含めない。
public func nearestSources<Vertex: Hashable, Neighbors: Sequence>(
  from sources: some Sequence<Vertex>, taking k: Int,
  neighbors: (Vertex) -> Neighbors
) -> [Vertex: [BreadthFirstVisit<Vertex>]] where Neighbors.Element == Vertex {
  guard k > 0 else { return [:] }
  var queue = BreadthFirstQueue(from: sources, seen: [Vertex: Set<Vertex>]()) {
    seen, vertex, source in
    (seen[vertex]?.count ?? 0) < k && seen[vertex, default: []].insert(source).inserted
  }
  var result: [Vertex: [BreadthFirstVisit<Vertex>]] = [:]
  while let visit = queue.next(neighbors: neighbors) {
    result[visit.vertex, default: []].append(visit)
  }
  return result
}
