/// Returns the sum of an arithmetic progression in constant time.
///
/// ```swift
/// arithmeticSum(first: 2, difference: 3, count: 4)  // 2 + 5 + 8 + 11 = 26
/// ```
///
/// The count must be nonnegative and the sum must fit in Int.
@inlinable
public func arithmeticSum(first: Int, difference: Int, count: Int) -> Int {
  precondition(count >= 0)
  let n = Int128(count)
  let endpoints = 2 * Int128(first) + (n - 1) * Int128(difference)
  return Int(n * endpoints / 2)
}

/// 等差数列の和
///
/// 隣り合う項の差が一定の数列を等差数列という。初項を a、公差を d とすると、第 n 項は a + (n − 1)d となる。
/// 数列を順に並べたものと逆に並べたものを足すと、どの組も初項と末項の和に等しい。
/// 同じ和を 2 回数えたので、和は n × (初項 + 末項) / 2 となる。項数が 0 の場合は 0 とする。
/// 2、5、8、11 の和は 4 × (2 + 11) / 2 = 26 である。
///
/// ```swift
/// arithmeticSum(first: 2, difference: 3, count: 4)  // 26
/// ```
@available(*, deprecated, renamed: "arithmeticSum(first:difference:count:)")
public func 等差数列の和(初項 first: Int, 公差 difference: Int, 項数 count: Int) -> Int {
  arithmeticSum(first: first, difference: difference, count: count)
}
