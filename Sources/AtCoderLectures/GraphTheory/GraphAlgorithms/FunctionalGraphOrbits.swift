extension FunctionalGraphProtocol {
  /// 始点自身を含め、訪問できる異なる頂点数を返す。
  func reachableCount(from start: Int) -> Int { fatalError() }
  /// 各サイクルを辺の向きに沿った頂点列で一度ずつ返す。
  func cycles() -> [[Int]] { fatalError() }

  /// 始点からの列をサイクルに入る前と一周分に分ける。
  func orbit(from start: Int) -> (prefix: [Int], cycle: [Int]) { fatalError() }
}
