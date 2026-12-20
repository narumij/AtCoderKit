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
}

/// 親配列または子の一覧からの構築。
extension RootedTree {
  /// 根だけを nil とした木の親配列から作る。
  init(parents: [Int?]) { fatalError() }

  /// 根と各頂点の子の一覧から作る。
  init(root: Int, children: [[Int]]) { fatalError() }
}

// MARK: - 表現からの構築

extension RootedTree {
  /// 親配列の nil の位置を根とする。
  init(from parents: ParentArray) { fatalError() }
}

extension RootedTree: RootedTreeProtocol, ParentLookup, ChildEnumeration {
  var vertexCount: Int { fatalError() }
}
