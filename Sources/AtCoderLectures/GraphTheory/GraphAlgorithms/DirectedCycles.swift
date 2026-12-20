extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 有向サイクルを始終点込みで一本返す。存在しなければ nil を返す。
  func cycle() -> [Int]? { fatalError() }
}
