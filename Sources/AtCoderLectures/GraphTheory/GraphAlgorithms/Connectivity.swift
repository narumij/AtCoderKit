extension UndirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 全頂点がつながっているかを返す。
  public var isConnected: Bool { vertexCount > 0 && connectedComponents().count == 1 }

  /// 孤立点を含め、連結成分ごとに頂点をまとめる。
  public func connectedComponents() -> [[Int]] { components(0..<vertexCount, neighbors(of:)) }
}
