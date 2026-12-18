import AtCoder

/// 頂点 0..<count を結ぶ辺を入力順に調べ、異なる連結成分を結ぶ辺だけを採用する。
/// endpoints で辺の両端を取り出し、採用した辺を順に accept に渡す。
/// 重みの昇順で渡すと最小全域森、降順で渡すと最大全域森が得られる。
public func kruskal<Edges: Sequence>(
  count: Int,
  edges: Edges,
  endpoints: (Edges.Element) -> (Int, Int),
  accept: (Edges.Element) -> Void
) {
  guard count > 1 else { return }
  var uf = DSU(count)
  var remaining = count - 1

  for edge in edges {
    let (u, v) = endpoints(edge)
    guard !uf.same(u, v) else { continue }
    uf.merge(u, v)
    accept(edge)

    remaining -= 1
    if remaining == 0 { break }
  }
}
