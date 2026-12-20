/// 左の子と右の子を区別する根付き二分木。
public struct BinaryTree {
  private let tree: RootedTree
  private let left, right: [Int?]

  /// 左右の子がない箇所を nil で表した木から作る。
  public init(root: Int, left: [Int?], right: [Int?]) {
    precondition(left.count == right.count)
    self.left = left
    self.right = right
    tree = RootedTree(
      root: root, children: left.indices.map { [left[$0], right[$0]].compactMap { $0 } })
  }

  /// 左の子を返す。いなければ nil を返す。
  public func leftChild(of vertex: Int) -> Int? { left[vertex] }

  /// 右の子を返す。いなければ nil を返す。
  public func rightChild(of vertex: Int) -> Int? { right[vertex] }

  /// 左、親、右の順にたどる。
  public func inorder() -> [Int] {
    var stack = [Int]()
    var result = [Int]()
    var v: Int? = root
    while v != nil || !stack.isEmpty {
      while let u = v {
        stack.append(u)
        v = left[u]
      }
      let u = stack.removeLast()
      result.append(u)
      v = right[u]
    }
    return result
  }
}

extension BinaryTree: RootedTreeProtocol, ChildEnumeration {
  public var vertexCount: Int { left.count }
  public var root: Int { tree.root }

  /// 存在する子だけを左、右の順に返す。左右の区別が必要なら leftChild と rightChild を使う。
  public func children(of vertex: Int) -> [Int] { tree.children(of: vertex) }
}
