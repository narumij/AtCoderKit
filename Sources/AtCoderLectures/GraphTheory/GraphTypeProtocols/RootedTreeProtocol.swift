/// 根を一つ決めた木。親の参照と子の列挙は独立に選べる。
public protocol RootedTreeProtocol: TreeProtocol {
  /// 根の頂点番号を返す。
  var root: Int { get }
}
