// §8 木の用語
extension UndirectedGraph {
  /// 木の頂点を一つ選び、その頂点を根とする。
  func rooted(at vertex: Int) -> RootedTree { fatalError() }
}

struct RootedTree {
  /// 根の頂点番号を返す。
  var root: Int { fatalError() }

  /// 親を返す。根には親がいないので nil を返す。
  func parent(of vertex: Int) -> Int? { fatalError() }

  /// 直属の子を返す。
  func children(of vertex: Int) -> [Int] { fatalError() }

  /// 子がいないかを返す。
  func isLeaf(_ vertex: Int) -> Bool { fatalError() }

  /// 根から指定した頂点までの辺数を返す。
  func depth(of vertex: Int) -> Int { fatalError() }

  /// 指定した頂点からその下の最も遠い葉までの辺数を返す。
  func height(of vertex: Int) -> Int { fatalError() }

  /// 指定した頂点自身を含む部分木の頂点数を返す。
  func subtreeSize(of vertex: Int) -> Int { fatalError() }

  /// 根から両頂点への経路に共通する最も深い頂点を返す。
  func lowestCommonAncestor(_ u: Int, _ v: Int) -> Int { fatalError() }
}
