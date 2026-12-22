/// 最短経路の一例と総数。平行辺は区別し、総数が Int を超えた場合は count だけ nil。
public struct BidirectionalResult<Vertex> {
  public let path: [Vertex]
  public let count: Int?
  public var distance: Int { path.count - 1 }
}

private let pathLimit = UInt(Int.max) + 1

private struct Wave<Vertex: Hashable> {
  let start: Vertex
  var layer: [Vertex]
  var ways: [Vertex: UInt]
  var parent: [Vertex: Vertex] = [:]
  var depth = 0

  init(_ start: Vertex) {
    self.start = start
    layer = [start]
    ways = [start: 1]
  }

  mutating func advance<Neighbors: Sequence>(_ neighbors: (Vertex) -> Neighbors)
  where Neighbors.Element == Vertex {
    var next: [Vertex] = []
    var counts: [Vertex: UInt] = [:]
    for v in layer {
      let n = ways[v]!
      for w in neighbors(v) {
        if let old = counts[w] {
          counts[w] = old + min(pathLimit - old, n)
        } else if w != start && parent[w] == nil {
          next.append(w)
          parent[w] = v
          counts[w] = n
        }
      }
    }
    // (astra) 既訪問の判定には始点と親の表を使う。合流の判定に必要なのは最新層の件数だけ。
    ways = counts
    layer = next
    depth += 1
  }

  func appendAncestors(of vertex: Vertex, to path: inout [Vertex]) {
    var current = vertex
    while let p = parent[current] {
      path.append(p)
      current = p
    }
  }
}

/// 単位コストのグラフで小さい側の層を一段ずつ展開する。
/// backward は入辺を逆向きにたどる。平行辺の本数も forward と一致させる。
/// 両側の合計距離が上限を超える経路は調べない。上限内に解がなければ nil。
/// 返す経路は列挙順の先頭とは限らない。
public func bidirectionalBFS<Vertex: Hashable, Out: Sequence, In: Sequence>(
  from start: Vertex, to goal: Vertex, through limit: Int = .max,
  forward: (Vertex) -> Out, backward: (Vertex) -> In
) -> BidirectionalResult<Vertex>? where Out.Element == Vertex, In.Element == Vertex {
  guard limit >= 0 else { return nil }
  var left = Wave(start)
  var right = Wave(goal)
  while !left.layer.isEmpty && !right.layer.isEmpty {
    // (astra) 初めて交わる時点では、共通頂点は必ず両側の最新層にある。
    let smaller = left.layer.count <= right.layer.count ? left.layer : right.layer
    var total: UInt128 = 0
    var meeting: Vertex?
    for v in smaller {
      guard let a = left.ways[v], let b = right.ways[v] else { continue }
      if meeting == nil { meeting = v }
      total += UInt128(a) * UInt128(b)
      if total >= UInt128(pathLimit) { break }
    }
    if let v = meeting {
      var path = [v]
      path.reserveCapacity(left.depth + right.depth + 1)
      left.appendAncestors(of: v, to: &path)
      path.reverse()
      right.appendAncestors(of: v, to: &path)
      return BidirectionalResult(path: path, count: Int(exactly: total))
    }
    guard left.depth + right.depth < limit else { return nil }
    if (left.layer.count, left.depth) <= (right.layer.count, right.depth) {
      left.advance(forward)
    } else {
      right.advance(backward)
    }
  }
  return nil
}
