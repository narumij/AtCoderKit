/// 異なる二頂点が必ず一本の辺で結ばれる無向完全グラフ。
public struct CompleteGraph {
  private let n: Int

  /// 辺を列挙せず頂点数だけで指定する。
  public init(vertexCount: Int) {
    precondition(vertexCount >= 0)
    n = vertexCount
  }

  /// 順序を無視した異なる二頂点の組の数を返す。
  public var edgeCount: Int { n * (n - 1) / 2 }

  /// 自身を除くすべての頂点を返す。
  public func neighbors(of vertex: Int) -> [Int] { (0..<n).filter { $0 != vertex } }

  /// 対称な重み関数を使い、最小全域木の辺を返す。
  public func minimumSpanningTree<Weight: Comparable>(weight: (Int, Int) -> Weight) -> [(Int, Int)] {
    guard n > 1 else { return [] }
    var best = [Weight?](repeating: nil, count: n)
    var used = Array(repeating: false, count: n)
    var parent = Array(repeating: 0, count: n)
    var v = 0
    var result = [(Int, Int)]()
    for _ in 1..<n {
      used[v] = true
      var next: Int?
      for u in 0..<n where !used[u] {
        let w = weight(v, u)
        if best[u] == nil || w < best[u]! {
          best[u] = w
          parent[u] = v
        }
        if next == nil || best[u]! < best[next!]! { next = u }
      }
      v = next!
      result.append((parent[v], v))
    }
    return result
  }

  /// 最小色数で辺を塗り分け、同じ色の辺をまとめて返す。
  public func edgeColoring() -> [[(Int, Int)]] {
    guard n > 1 else { return [] }
    let m = n + n % 2
    var ring = Array(0..<m)
    var rounds = [[(Int, Int)]]()
    for _ in 1..<m {
      var pairs = [(Int, Int)]()
      for i in 0..<(m / 2) {
        let a = ring[i]
        let b = ring[m - 1 - i]
        if a < n && b < n { pairs.append((a, b)) }
      }
      rounds.append(pairs)
      let last = ring.removeLast()
      ring.insert(last, at: 1)
    }
    return rounds
  }
}

extension CompleteGraph: UndirectedGraphProtocol, NeighborEnumeration {
  /// 完全グラフの頂点数を返す。
  public var vertexCount: Int { n }
}
