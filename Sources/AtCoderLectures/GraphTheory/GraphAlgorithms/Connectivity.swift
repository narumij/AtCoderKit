extension UndirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 全頂点がつながっているかを返す。
  var isConnected: Bool { fatalError() }

  /// 孤立点を含め、連結成分ごとに頂点をまとめる。
  func connectedComponents() -> [[Int]] { fatalError() }
}
