extension TreeProtocol where Self: NeighborEnumeration<Int> {
  /// 二頂点を結ぶ唯一のパスを頂点列で返す。
  func path(from start: Int, to goal: Int) -> [Int] { breadthFirst(self, start).path(to: goal)! }

  /// 最も長いパスを頂点列で一本返す。
  func diameter() -> [Int] {
    guard vertexCount > 0 else { return [] }
    func farthest(_ r: BFSResult) -> Int {
      r.distances.indices.max { r.distances[$0]! < r.distances[$1]! }!
    }
    let r = breadthFirst(self, farthest(breadthFirst(self, 0)))
    return r.path(to: farthest(r))!
  }

  /// 他の頂点までの最大距離が最小になる頂点を返す。
  func centers() -> [Int] {
    let path = diameter()
    guard !path.isEmpty else { return [] }
    return Array(path[((path.count - 1) / 2)...(path.count / 2)])
  }

  /// 取り除いた後の各成分の大きさが元の頂点数の半分以下になる頂点を返す。
  func centroids() -> [Int] {
    guard vertexCount > 0 else { return [] }
    let tree = RootedTree(root: 0, adjacency: (0..<vertexCount).map { Array(neighbors(of: $0)) })
    let sizes = tree.descendantCounts().map { $0 + 1 }
    return sizes.indices.filter { v in
      vertexCount - sizes[v] <= vertexCount / 2
        && tree.children(of: v).allSatisfy { sizes[$0] <= vertexCount / 2 }
    }
  }
}
