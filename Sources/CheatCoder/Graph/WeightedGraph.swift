import AtCoderLectures

public extension WeightedGraph {
  /// 非負の重みを持つ無向グラフで、始点からの最短距離と経路を求める。
  @available(*, deprecated, renamed: "dijkstra(from:)")
  func ダイクストラ法(from start: Int) -> DijkstraResult<Weight> {
    dijkstra(from: start)
  }

  /// 最小全域木の重みと採用した辺の入力番号（0始まり）を返す。非連結なら nil。
  @available(*, deprecated, renamed: "minimumSpanningTree()")
  func クラスカル法() -> (weight: Weight, edges: [Int])? {
    minimumSpanningTree()
  }
}

public extension WeightedDirectedGraph {
  /// 非負の重みを持つ有向グラフで、辺の向きに従って最短距離と経路を求める。
  @available(*, deprecated, renamed: "dijkstra(from:)")
  func ダイクストラ法(from start: Int) -> DijkstraResult<Weight> {
    dijkstra(from: start)
  }
}
