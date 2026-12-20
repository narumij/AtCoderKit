extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 互いに行き来できる頂点を強連結成分ごとにまとめる。
  func stronglyConnectedComponents() -> [[Int]] { fatalError() }
}
