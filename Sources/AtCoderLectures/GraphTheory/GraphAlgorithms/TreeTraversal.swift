extension RootedTreeProtocol where Self: ChildEnumeration {
  /// 子がいないかを返す。
  func isLeaf(_ vertex: Int) -> Bool { fatalError() }

  /// 指定した頂点からその下の最も遠い葉までの辺数を返す。
  func height(of vertex: Int) -> Int { fatalError() }

  /// 指定した頂点自身を含む部分木の頂点数を返す。
  func subtreeSize(of vertex: Int) -> Int { fatalError() }

  /// 深さ優先で各頂点に入った順に返す。
  func preorder() -> [Int] { fatalError() }

  /// 深さ優先で各頂点から帰る順に返す。
  func postorder() -> [Int] { fatalError() }

  /// 行きがけ順の配列で、自身を含む部分木に対応する添字範囲を返す。
  func subtreeRange(of vertex: Int) -> Range<Int> { fatalError() }

  /// 深さの浅い順に、各段を左から右へたどる。
  func levelOrder() -> [Int] { fatalError() }
}
