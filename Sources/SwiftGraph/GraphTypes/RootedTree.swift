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

/// 親配列からの構築と、根を決めてから使う操作。
extension RootedTree {
  /// 根だけを nil とした木の親配列から作る。
  init(parents: [Int?]) { fatalError() }

  /// 根と各頂点の子の一覧から作る。
  init(root: Int, children: [[Int]]) { fatalError() }

  /// 根から v までのパスに u が含まれるかを返す。自身も含む。
  func isAncestor(_ u: Int, of v: Int) -> Bool { fatalError() }

  /// 非負の指定回数だけ親へ進む。根を越えれば nil を返す。
  func ancestor(of vertex: Int, steps: Int) -> Int? { fatalError() }

  /// 向きを無視した二頂点間の辺数を返す。
  func distance(from u: Int, to v: Int) -> Int { fatalError() }

  /// 深さ優先で各頂点に入った順に返す。
  func preorder() -> [Int] { fatalError() }

  /// 深さ優先で各頂点から帰る順に返す。
  func postorder() -> [Int] { fatalError() }

  /// 行きがけ順の配列で、自身を含む部分木に対応する添字範囲を返す。
  func subtreeRange(of vertex: Int) -> Range<Int> { fatalError() }
}

// MARK: - 表現からの構築

extension RootedTree {
  /// 親配列の nil の位置を根とする。
  init(from parents: ParentArray) { fatalError() }
}
