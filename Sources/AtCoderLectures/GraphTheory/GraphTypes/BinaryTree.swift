/// 左の子と右の子を区別する根付き二分木。
struct BinaryTree {
  /// 左右の子がない箇所を nil で表した木から作る。
  init(root: Int, left: [Int?], right: [Int?]) { fatalError() }

  /// 左の子を返す。いなければ nil を返す。
  func leftChild(of vertex: Int) -> Int? { fatalError() }

  /// 右の子を返す。いなければ nil を返す。
  func rightChild(of vertex: Int) -> Int? { fatalError() }

  /// 左、親、右の順にたどる。
  func inorder() -> [Int] { fatalError() }
}

extension BinaryTree: RootedTreeProtocol, ChildEnumeration {
  var vertexCount: Int { fatalError() }
  var root: Int { fatalError() }

  /// 存在する子だけを左、右の順に返す。左右の区別が必要なら leftChild と rightChild を使う。
  func children(of vertex: Int) -> [Int] { fatalError() }
}
