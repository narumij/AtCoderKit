/// 左の子と右の子を区別する根付き二分木。
struct BinaryTree {
  /// 左右の子がない箇所を nil で表した木から作る。
  init(root: Int, left: [Int?], right: [Int?]) { fatalError() }

  /// 左の子を返す。いなければ nil を返す。
  func leftChild(of vertex: Int) -> Int? { fatalError() }

  /// 右の子を返す。いなければ nil を返す。
  func rightChild(of vertex: Int) -> Int? { fatalError() }

  /// 親、左、右の順にたどる。
  func preorder() -> [Int] { fatalError() }

  /// 左、親、右の順にたどる。
  func inorder() -> [Int] { fatalError() }

  /// 左、右、親の順にたどる。
  func postorder() -> [Int] { fatalError() }

  /// 深さの浅い順に、各段を左から右へたどる。
  func levelOrder() -> [Int] { fatalError() }
}
