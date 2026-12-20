extension UndirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// すべての辺が異なる二組の間を結ぶように頂点を分けられるかを返す。
  var isBipartite: Bool { fatalError() }

  /// 二部グラフなら二組の頂点を返す。分けられなければ nil を返す。
  func bipartition() -> (left: [Int], right: [Int])? { fatalError() }

  /// 二部グラフにできない場合に奇サイクルを始終点込みで一本返す。それ以外は nil を返す。
  func oddCycle() -> [Int]? { fatalError() }
}
