extension RootedTreeProtocol where Self: ParentLookup {
  /// 根から v までのパスに u が含まれるかを返す。自身も含む。
  public func isAncestor(_ u: Int, of v: Int) -> Bool {
    let a = depth(of: u)
    let b = depth(of: v)
    return a <= b && ancestor(of: v, steps: b - a) == u
  }

  /// 向きを無視した二頂点間の辺数を返す。
  public func distance(from u: Int, to v: Int) -> Int {
    depth(of: u) + depth(of: v) - 2 * depth(of: lowestCommonAncestor(u, v))
  }
}
