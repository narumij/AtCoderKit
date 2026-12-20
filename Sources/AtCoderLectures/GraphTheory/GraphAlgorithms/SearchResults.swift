struct BFSResult {
  /// 始点から各頂点への最小辺数を返す。到達できない頂点は nil とする。
  var distances: [Int?] { fatalError() }

  /// 始点と終点を含む最短経路を一本返す。到達できなければ nil を返す。
  func path(to goal: Int) -> [Int]? { fatalError() }
}

struct DijkstraResult<Weight> {
  /// 始点から各頂点への最小コストを返す。到達できない頂点は nil とする。
  var distances: [Weight?] { fatalError() }

  /// 始点と終点を含む最小コストの経路を一本返す。到達できなければ nil を返す。
  func path(to goal: Int) -> [Int]? { fatalError() }
}
