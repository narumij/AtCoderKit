import AlgorithmsExtra

extension ShortestPaths {
  /// 最短経路を隣接列の順に並べ、各経路の得点を区間集計する。
  /// 経路数は Int、累積得点と途中の積・和は Int128 に収まること。
  /// 境界探索には、区間を広げて一度偽になると真に戻らない条件を使う。
  public func scoreSums(
    _ score: (Vertex, Int, Vertex) -> Int
  ) -> RankedPathReductions<(vertex: Vertex, prefix: Int128, size: Int), Int128>? {
    guard let count else { return nil }
    var suffix: [Vertex: Int128] = [goal: 0]
    var steps: [Vertex: [(Vertex, Int128, Int)]] = [:]
    for layer in layers.dropLast().reversed() {
      for v in layer {
        let (sum, outgoing) = withoutActuallyEscaping(score) { score in
          edges[v]!.transduce(Int128.zero) { sum, edge in
            let gain = Int128(score(v, edge.key, edge.child))
            let next = sum + (suffix[edge.child]! + gain * Int128(edge.count))
            return (next, (edge.child, gain, Int(edge.count)))
          }
        }
        steps[v] = outgoing
        suffix[v] = sum
      }
    }
    return RankedPathReductions(
      root: (start, 0, count), identity: 0, combine: +, count: { $0.size },
      aggregate: { node in
        node.prefix * Int128(node.size) + suffix[node.vertex]!
      },
      children: { node in
        (steps[node.vertex] ?? []).map { v, gain, size in (v, node.prefix + gain, size) }
      })
  }
}
