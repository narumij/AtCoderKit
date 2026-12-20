public struct BreadthFirstVisit<Vertex> {
  public let vertex: Vertex
  public let source: Vertex
  public let parent: Vertex?
  public let distance: Int
}

// キューは到達順を決める。どの到達を残すかは admit が決める。
// 既訪問の記録もキューと一緒にイテレータごとに保持する。
struct BreadthFirstQueue<Vertex, Seen> {
  typealias Visit = BreadthFirstVisit<Vertex>
  private var seen: Seen
  private let admit: (inout Seen, Vertex, Vertex) -> Bool
  private var queue: [Visit] = []
  private var head = 0
  private let limit: Int

  init(
    from sources: some Sequence<Vertex>, through limit: Int = .max, seen: Seen,
    admit: @escaping (inout Seen, Vertex, Vertex) -> Bool
  ) {
    self.seen = seen
    self.admit = admit
    self.limit = limit
    if limit >= 0 {
      for v in sources where admit(&self.seen, v, v) {
        queue.append(Visit(vertex: v, source: v, parent: nil, distance: 0))
      }
    }
  }

  mutating func next<Neighbors: Sequence>(
    neighbors: (Vertex) -> Neighbors
  ) -> Visit? where Neighbors.Element == Vertex {
    // 次の要素が要求されて初めて、直前に返した頂点から先を調べる。
    if head > 0 {
      let visit = queue[head - 1]
      if visit.distance < limit {
        for w in neighbors(visit.vertex) where admit(&seen, w, visit.source) {
          queue.append(Visit(vertex: w, source: visit.source, parent: visit.vertex,
                             distance: visit.distance + 1))
        }
      }
    }
    guard head < queue.count else { return nil }
    defer { head += 1 }
    return queue[head]
  }
}

/// 有限個の始点から単位コストでたどり、各頂点の最初の到達だけを返す。
/// 同距離なら始点の順、次いで隣接列の順を優先する。始点の距離は 0。
public func breadthFirst<Vertex: Hashable, Neighbors: Sequence>(
  from sources: some Sequence<Vertex>,
  through limit: Int = .max,
  neighbors: @escaping (Vertex) -> Neighbors
) -> some Sequence<BreadthFirstVisit<Vertex>> where Neighbors.Element == Vertex {
  let queue = BreadthFirstQueue(from: sources, through: limit, seen: Set<Vertex>()) {
    seen, vertex, _ in seen.insert(vertex).inserted
  }
  return sequence(state: queue) { $0.next(neighbors: neighbors) }
}
