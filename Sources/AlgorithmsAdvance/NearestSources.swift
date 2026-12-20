/// 各頂点に到達する異なる始点を、距離の短い順に最大 k 個返す。同距離なら始点の順。
/// 単位コストで、どの始点から来ても同じ頂点から同じ辺をたどれる場合に使う。
/// 各頂点を最大 k 回展開する。到達不能な頂点は辞書に含めない。
public func nearestSources<Vertex: Hashable, Neighbors: Sequence>(
  from sources: some Sequence<Vertex>, taking k: Int,
  neighbors: (Vertex) -> Neighbors
) -> [Vertex: [BreadthFirstVisit<Vertex>]] where Neighbors.Element == Vertex {
  guard k > 0 else { return [:] }
  typealias Visit = BreadthFirstVisit<Vertex>
  var queue: [Visit] = []
  var seen: [Vertex: Set<Vertex>] = [:]
  var result: [Vertex: [Visit]] = [:]
  func enqueue(_ visit: Visit) {
    let v = visit.vertex
    guard (seen[v]?.count ?? 0) < k, seen[v, default: []].insert(visit.source).inserted
    else { return }
    queue.append(visit)
    result[v, default: []].append(visit)
  }
  for v in sources {
    enqueue(Visit(vertex: v, source: v, parent: nil, distance: 0))
  }
  var head = 0
  while head < queue.count {
    let visit = queue[head]
    head += 1
    for v in neighbors(visit.vertex) {
      enqueue(Visit(vertex: v, source: visit.source, parent: visit.vertex,
                    distance: visit.distance + 1))
    }
  }
  return result
}
