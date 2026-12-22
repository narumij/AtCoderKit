/// Returns the sum of the first `count` terms of an integer geometric progression.
///
/// ```swift
/// geometricSum(first: 2, ratio: 3, count: 4)  // 2 + 6 + 18 + 54 = 80
/// ```
///
/// The count must be nonnegative and the sum must fit in Int.
/// Runs in O(count) time and O(1) space. A zero first term or a ratio
/// of 0, 1, or -1 takes constant time.
@inlinable
public func geometricSum(first: Int, ratio: Int, count: Int) -> Int {
  precondition(count >= 0)
  guard count > 0, first != 0 else { return 0 }
  switch ratio {
  case 0: return first
  case 1: return first * count
  case -1: return count.isMultiple(of: 2) ? 0 : first
  default:
    var sum = first
    for _ in 1..<count {
      sum = Int(Int128(sum) * Int128(ratio) + Int128(first))
    }
    return sum
  }
}

/// 等比数列の和
///
/// 前の項に一定の数を掛けて次の項を作る数列を等比数列といい、掛ける数を公比という。
/// 初項を a、公比を r とすると、最初の n 項の和は S = a + ar + … + arⁿ⁻¹ となる。
/// S から rS を引くと途中の項が消え、(1 − r)S = a − arⁿ が残る。
/// したがって r ≠ 1 のとき S = a(1 − rⁿ)/(1 − r)、r = 1 のとき S = na となる。
///
/// 例えば 2、6、18、54 の和は 2 × (1 − 3⁴)/(1 − 3) = 80 である。
/// 項数が 0 の場合は 0 を返す。初項と公比は整数とし、和が Int に収まる範囲で使用する。
///
/// ```swift
/// geometricSum(first: 2, ratio: 3, count: 4)  // 80
/// ```
@available(*, deprecated, renamed: "geometricSum(first:ratio:count:)")
public func 等比数列の和(初項 first: Int, 公比 ratio: Int, 項数 count: Int) -> Int {
  geometricSum(first: first, ratio: ratio, count: count)
}

/// Returns the sum if it is at most `limit`, or nil as soon as it exceeds the limit.
///
/// All arguments must be nonnegative. Runs in O(count) time and O(1) space.
///
/// ```swift
/// geometricSum(first: 1, ratio: 7, count: 4, upTo: 400)  // Optional(400)
/// ```
@inlinable
public func geometricSum(first: Int, ratio: Int, count: Int, upTo limit: Int) -> Int? {
  precondition(first >= 0 && ratio >= 0 && count >= 0 && limit >= 0)
  guard count > 0 && first != 0 else { return 0 }
  guard first <= limit else { return nil }
  if ratio == 0 { return first }
  if ratio == 1 { return count <= limit / first ? first * count : nil }
  let threshold = (limit - first) / ratio
  var sum = first
  for _ in 1..<count {
    guard sum <= threshold else { return nil }
    sum = sum * ratio + first
  }
  return sum
}

/// 上限付きの等比数列の和
///
/// 初項 a と公比 r が非負なら、項を加えても和は減らない。
/// 最初の k 項の和を S とすると、次の和は rS + a である。
/// r が正のとき、rS + a ≤ L は S ≤ ⌊(L − a)/r⌋ と同値なので、掛け算の前に上限を判定できる。
/// 初項、公比、項数、上限はすべて非負とする。和が上限を超えると nil を返す。
///
/// ```swift
/// geometricSum(first: 1, ratio: 7, count: 4, upTo: 399)  // nil
/// ```
@available(*, deprecated, renamed: "geometricSum(first:ratio:count:upTo:)")
public func 等比数列の和(初項 first: Int, 公比 ratio: Int, 項数 count: Int, 上限 limit: Int) -> Int? {
  geometricSum(first: first, ratio: ratio, count: count, upTo: limit)
}

/// Returns the sum modulo a positive integer, including composite moduli.
///
/// The count must be nonnegative. No modular inverse is required.
/// Runs in O(log(count + 1)) time and O(1) space.
///
/// ```swift
/// geometricSum(first: 2, ratio: 3, count: 4, modulo: 12)  // 8
/// ```
@inlinable
public func geometricSum(first: Int, ratio: Int, count: Int, modulo modulus: Int) -> Int {
  precondition(count >= 0 && modulus > 0)
  let m = Int128(modulus)
  var power = Int128(ratio) % m
  var block = Int128(first) % m
  var sum: Int128 = 0
  var remaining = count
  while remaining > 0 {
    if remaining & 1 == 1 {
      sum = (sum * power + block) % m
    }
    block = (block * power + block) % m
    power = power * power % m
    remaining >>= 1
  }
  return Int(sum < 0 ? sum + m : sum)
}

/// 等比数列の和を正整数で割った余り
///
/// 公比を r、最初の k 項の和を Sₖ とする。次の k 項は各項を rᵏ 倍したものなので、
/// 最初の 2k 項の和は Sₖ + rᵏSₖ となる。例えば 2 + 6 + 18 + 54 は 8 + 3² × 8 と書ける。
/// この関係で項数を倍にしながら余りを求める。割り算を使わないため、法が合成数でも計算できる。
///
/// ```swift
/// geometricSum(first: 2, ratio: 3, count: 4, modulo: 12)  // 8
/// ```
@available(*, deprecated, renamed: "geometricSum(first:ratio:count:modulo:)")
public func 等比数列の和(初項 first: Int, 公比 ratio: Int, 項数 count: Int, 法 modulus: Int) -> Int {
  geometricSum(first: first, ratio: ratio, count: count, modulo: modulus)
}
