import AtCoder
import Collections

private struct Candidate<W: Comparable>: Comparable {
  let distance: W
  let vertex: Int
  static func < (lhs: Self, rhs: Self) -> Bool {
    lhs.distance == rhs.distance ? lhs.vertex < rhs.vertex : lhs.distance < rhs.distance
  }
}

/// 非負の重みを持つグラフで、始点からの最短距離と親を返す。到達できない頂点の距離は nil。
public func shortestDistances<G: WeightedNeighborEnumeration>(_ g: G, _ start: Int) -> DijkstraResult<
  G.Weight
> where G.Weight: Comparable & AdditiveArithmetic {
  var d = [G.Weight?](repeating: nil, count: g.vertexCount)
  var p = [Int?](repeating: nil, count: g.vertexCount)
  var q = Heap<Candidate<G.Weight>>()
  d[start] = .zero
  q.insert(Candidate(distance: .zero, vertex: start))
  while let item = q.popMin() {
    let v = item.vertex
    guard d[v] == item.distance else { continue }
    for (u, w) in g.neighbors(of: v) {
      precondition(w >= .zero)
      let x = item.distance + w
      if d[u] == nil || x < d[u]! {
        d[u] = x
        p[u] = v
        q.insert(Candidate(distance: x, vertex: u))
      }
    }
  }
  return DijkstraResult(distances: d, parents: p)
}

/// 隣接リストから全点対の最短距離を求める。到達不能は nil。負閉路がある場合は負の対角成分を検出した時点で返す。
public func allDistances<W: Comparable & AdditiveArithmetic>(_ rows: [[(Int, W)]]) -> [[W?]] {
  let indices = rows.indices
  var d = Array(repeating: [W?](repeating: nil, count: rows.count), count: rows.count)
  for u in indices {
    d[u][u] = .zero
    for (v, w) in rows[u] where d[u][v] == nil || w < d[u][v]! { d[u][v] = w }
  }
  for k in indices {
    // (astra) 負閉路を経由して距離を繰り返し減らす前に、呼び出し側へ負の対角成分を返す。
    if d[k][k]! < .zero { return d }
    for u in indices {
      guard let a = d[u][k] else { continue }
      for v in indices {
        guard let b = d[k][v] else { continue }
        let x = a + b
        if d[u][v] == nil || x < d[u][v]! { d[u][v] = x }
      }
    }
  }
  return d
}

/// 無向辺を指定順に選び、全域木の重みと入力辺の添字を返す。昇順なら最小、降順なら最大。非連結なら nil。
public func spanningTree<W: AdditiveArithmetic>(
  _ n: Int, _ edges: [(Int, Int, W)], _ before: (W, W) -> Bool
) -> (weight: W, edges: [Int])? {
  var dsu = DSU(n)
  var sum = W.zero
  var chosen = [Int]()
  for i in edges.indices.sorted(by: { before(edges[$0].2, edges[$1].2) }) {
    let (u, v, w) = edges[i]
    if dsu.unite(u, v) {
      chosen.append(i)
      sum += w
    }
  }
  return chosen.count == max(0, n - 1) ? (sum, chosen) : nil
}
