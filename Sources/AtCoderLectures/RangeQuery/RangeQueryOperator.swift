/// 更新のない列の区間積を求めるための演算。
///
/// `op` は結合則を満たすこと。可換性と単位元は必要ない。
/// `SparseTable` で使う場合は、さらにべき等性が必要になる。
public protocol RangeQueryOperator {
  associatedtype S
  static func op(_ x: S, _ y: S) -> S
}
