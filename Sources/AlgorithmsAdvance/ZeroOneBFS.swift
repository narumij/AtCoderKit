import Collections

/// 辺の費用が 0 または 1 のとき、各頂点への最小費用を返す。
/// 最初に見つけた時点では費用は未確定。キューの先頭から最小費用で取り出す。
public func zeroOneBFS<Vertex: Hashable, Neighbors: Sequence>(
  from sources: some Sequence<Vertex>,
  neighbors: (Vertex) -> Neighbors
) -> [Vertex: Int] where Neighbors.Element == (Vertex, Int) {
  var distances: [Vertex: Int] = [:]
  var queue: Deque<(Vertex, Int)> = []
  for source in sources where distances[source] == nil {
    distances[source] = 0
    queue.append((source, 0))
  }
  while let (v, cost) = queue.popFirst() {
    guard distances[v] == cost else { continue }
    for (w, weight) in neighbors(v) {
      precondition(weight == 0 || weight == 1)
      let next = cost + weight
      if let old = distances[w], old <= next { continue }
      distances[w] = next
      if weight == 0 {
        queue.prepend((w, next))
      } else {
        queue.append((w, next))
      }
    }
  }
  return distances
}
