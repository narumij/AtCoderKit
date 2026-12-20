extension DAGProtocol where Self: NeighborEnumeration<Int> {
  /// 辺数が最大のパスを頂点列で一本返す。空なら空配列を返す。
  func longestPath() -> [Int] { fatalError() }

  /// 始点からの最大辺数を頂点ごとに返す。到達不能なら nil とする。
  func longestDistances(from start: Int) -> [Int?] { fatalError() }
}
