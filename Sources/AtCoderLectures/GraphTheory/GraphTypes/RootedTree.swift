// (astra) §8 木の用語
extension UndirectedGraph {
  /// 木の頂点を一つ選び、その頂点を根とする。
  public func rooted(at vertex: Int) -> RootedTree { Tree(self)!.rooted(at: vertex) }
}

public struct RootedTree {
  private let parents: ParentArray
  private let rows: [[Int]]
  public init(root: Int, adjacency: [[Int]]) {
    var children = [[Int]](repeating: [], count: adjacency.count)
    var stack = [(root, -1)]
    var seen = Set<Int>([root])
    while let (v, parent) = stack.popLast() {
      for u in adjacency[v] where u != parent {
        precondition(seen.insert(u).inserted)
        children[v].append(u)
        stack.append((u, v))
      }
    }
    self.init(root: root, children: children)
  }
  /// 根の頂点番号を返す。
  public var root: Int { parents.root }

  /// 親を返す。根には親がいないので nil を返す。
  public func parent(of vertex: Int) -> Int? { parents.parent(of: vertex) }

  /// 直属の子を返す。
  public func children(of vertex: Int) -> [Int] { rows[vertex] }
}

/// 親配列または子の一覧からの構築。
extension RootedTree {
  /// 根だけを nil とした木の親配列から作る。
  public init(parents: [Int?]) { self.init(from: ParentArray(parents)) }

  /// 根と各頂点の子の一覧から作る。
  public init(root: Int, children: [[Int]]) {
    var p = [Int?](repeating: nil, count: children.count)
    for v in children.indices {
      for u in children[v] {
        precondition(u != root && p[u] == nil)
        p[u] = v
      }
    }
    parents = ParentArray(p)
    precondition(parents.root == root)
    rows = children
  }
}

// MARK: - 表現からの構築

extension RootedTree {
  /// 親配列の nil の位置を根とする。
  public init(from parents: ParentArray) {
    self.parents = parents
    var rows = [[Int]](repeating: [], count: parents.vertexCount)
    for v in rows.indices { if let p = parents.parent(of: v) { rows[p].append(v) } }
    self.rows = rows
  }
}

extension RootedTree: RootedTreeProtocol, ParentLookup, ChildEnumeration {
  public var vertexCount: Int { rows.count }
}
