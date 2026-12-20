public struct BreadthFirstVisit<Vertex> {
  public let vertex: Vertex
  public let source: Vertex
  public let parent: Vertex?
  public let distance: Int
}

/// 有限個の始点から単位コストでたどり、各頂点の最初の到達だけを返す。
/// 同距離なら始点の順、次いで隣接列の順を優先する。始点の距離は 0。
public func breadthFirst<Vertex: Hashable, Neighbors: Sequence>(
  from sources: some Sequence<Vertex>,
  through limit: Int = .max,
  neighbors: @escaping (Vertex) -> Neighbors
) -> some Sequence<BreadthFirstVisit<Vertex>> where Neighbors.Element == Vertex {
  typealias Visit = BreadthFirstVisit<Vertex>
  var seen = Set<Vertex>()
  var queue: [Visit] = []
  if limit >= 0 {
    for v in sources where seen.insert(v).inserted {
      queue.append(Visit(vertex: v, source: v, parent: nil, distance: 0))
    }
  }
  return sequence(state: (seen: seen, queue: queue, head: 0)) { state in
    // 次の要素が要求されて初めて、直前に返した頂点から先を調べる。
    if state.head > 0 {
      let visit = state.queue[state.head - 1]
      if visit.distance < limit {
        for w in neighbors(visit.vertex) where state.seen.insert(w).inserted {
          state.queue.append(Visit(vertex: w, source: visit.source, parent: visit.vertex,
                                   distance: visit.distance + 1))
        }
      }
    }
    guard state.head < state.queue.count else { return nil }
    defer { state.head += 1 }
    return state.queue[state.head]
  }
}
