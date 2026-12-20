extension RootedTreeProtocol where Self: ParentLookup {
  /// 根から v までのパスに u が含まれるかを返す。自身も含む。
  func isAncestor(_ u: Int, of v: Int) -> Bool { fatalError() }

  /// 向きを無視した二頂点間の辺数を返す。
  func distance(from u: Int, to v: Int) -> Int { fatalError() }
}
