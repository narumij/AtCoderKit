extension TreeProtocol where Self: NeighborEnumeration<Int> {
  /// 二頂点を結ぶ唯一のパスを頂点列で返す。
  @inlinable
  public func path(from start: Int, to goal: Int) -> [Int] { bfs(from: start).path(to: goal)! }

  /// 最も長いパスを頂点列で一本返す。
  @inlinable
  public func diameter() -> [Int] {
    guard vertexCount > 0 else { return [] }
    func farthest(_ r: BFSResult) -> Int {
      r.distances.indices.max { r.distances[$0]! < r.distances[$1]! }!
    }
    let r = bfs(from: farthest(bfs(from: 0)))
    return r.path(to: farthest(r))!
  }

  /// 他の頂点までの最大距離が最小になる頂点を返す。
  @inlinable
  public func centers() -> [Int] {
    let path = diameter()
    guard !path.isEmpty else { return [] }
    return Array(path[((path.count - 1) / 2)...(path.count / 2)])
  }

  /// 取り除いた後の各成分の大きさが元の頂点数の半分以下になる頂点を返す。
  @inlinable
  public func centroids() -> [Int] {
    guard vertexCount > 0 else { return [] }
    let (search, order) = breadthFirst(self, 0)
    let half = vertexCount / 2
    var sizes = [Int](repeating: 1, count: vertexCount)
    var candidate = [Bool](repeating: true, count: vertexCount)
    // (astra) 木では逆順にたどれば、親を処理する前に全ての子の部分木が確定する。
    for v in order.reversed() {
      if vertexCount - sizes[v] > half { candidate[v] = false }
      if let parent = search.parents[v] {
        if sizes[v] > half { candidate[parent] = false }
        sizes[parent] += sizes[v]
      }
    }
    return candidate.indices.filter { candidate[$0] }
  }
}
