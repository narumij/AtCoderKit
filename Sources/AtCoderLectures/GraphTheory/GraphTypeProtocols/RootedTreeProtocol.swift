/// 根を一つ決めた木。親の参照と子の列挙は独立に選べる。
protocol RootedTreeProtocol: TreeProtocol {
  /// 根の頂点番号を返す。
  var root: Int { get }
}

// 深さ、指定世代の祖先、最小共通祖先は ParentLookup の操作を使う。
extension RootedTreeProtocol where Self: ParentLookup {
  /// 根から v までのパスに u が含まれるかを返す。自身も含む。
  func isAncestor(_ u: Int, of v: Int) -> Bool { fatalError() }

  /// 向きを無視した二頂点間の辺数を返す。
  func distance(from u: Int, to v: Int) -> Int { fatalError() }
}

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

extension RootedTree: RootedTreeProtocol, ParentLookup, ChildEnumeration {
  var vertexCount: Int { fatalError() }
}

extension ParentArray: RootedTreeProtocol {
  /// 親が nil の頂点を返す。
  var root: Int { fatalError() }
}

extension BinaryTree: RootedTreeProtocol, ChildEnumeration {
  var vertexCount: Int { fatalError() }
  var root: Int { fatalError() }

  /// 存在する子だけを左、右の順に返す。左右の区別が必要なら leftChild と rightChild を使う。
  func children(of vertex: Int) -> [Int] { fatalError() }
}
