extension RootedTreeProtocol where Self: ParentLookup {
  /// 根から v までのパスに u が含まれるかを返す。自身も含む。
  public func isAncestor(_ u: Int, of v: Int) -> Bool {
    sequence(first: v, next: parent(of:)).contains(u)
  }

  /// 向きを無視した二頂点間の辺数を返す。
  public func distance(from u: Int, to v: Int) -> Int {
    commonAncestorAndDistance(u, v).distance
  }
}
