/// Returns the sum of an arithmetic progression in constant time.
///
///     arithmeticSum(first: 2, difference: 3, count: 4)  // 2 + 5 + 8 + 11 = 26
///
/// The count must be nonnegative and the sum must fit in Int.
@inlinable
public func arithmeticSum(first: Int, difference: Int, count: Int) -> Int {
  precondition(count >= 0)
  let n = Int128(count)
  let endpoints = 2 * Int128(first) + (n - 1) * Int128(difference)
  return Int(n * endpoints / 2)
}

/// 初項、公差、項数から求める等差数列の和。項数が 0 なら和も 0。
@available(*, deprecated, renamed: "arithmeticSum(first:difference:count:)")
public func 等差数列の和(初項 first: Int, 公差 difference: Int, 項数 count: Int) -> Int {
  arithmeticSum(first: first, difference: difference, count: count)
}
