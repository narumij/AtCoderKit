/// 末尾の軸から余りを取り、直積の総数や各軸の候補配列を作らずに位置を求める。
public func unrankProduct(_ widths: [Int], at index: Int) -> [Int]? {
  guard index >= 0 else { return nil }
  var quotient = index
  var result = widths
  for i in widths.indices.reversed() {
    guard widths[i] > 0 else { return nil }
    (quotient, result[i]) = quotient.quotientAndRemainder(dividingBy: widths[i])
  }
  return quotient == 0 ? result : nil
}

/// 順列の各段の選択肢は n, n-1, ... 個。同じ段ではどの枝も同じ件数を持つ。
public func unrankPermutation(of n: Int, taking k: Int, at index: Int) -> [Int]? {
  guard n >= 0, (0...n).contains(k),
    let positions = unrankProduct((0..<k).map { n - $0 }, at: index)
  else { return nil }
  // 使用済みの位置だけを昇順に持つ。領域は O(k)、位置の復元は合計 O(k²)。
  var used: [Int] = []
  return positions.map { position in
    var value = position
    var i = 0
    while i < used.count && used[i] <= value {
      value += 1
      i += 1
    }
    used.insert(value, at: i)
    return value
  }
}

/// 組合せでは枝ごとに件数が違う。通過する枝だけ正確な件数を求める。
public func unrankCombination(of n: Int, taking k: Int, at index: Int) -> [Int]? {
  guard n >= 0, (0...n).contains(k), index >= 0 else { return nil }
  var remaining = index
  var start = 0
  var result: [Int] = []
  for left in (0..<k).reversed() {
    if left == 0 {
      guard remaining < n - start else { return nil }
      result.append(start + remaining)
      return result
    }
    while start < n - left {
      let m = n - start - 1
      var size: UInt128 = 1
      for i in 0..<min(left, m - left) {
        size = size * UInt128(m - i) / UInt128(i + 1)
        if size > UInt128(remaining) { break }
      }
      if size > UInt128(remaining) {
        result.append(start)
        start += 1
        break
      }
      remaining -= Int(size)
      start += 1
    }
    if result.count != k - left { return nil }
  }
  return remaining == 0 ? result : nil
}
