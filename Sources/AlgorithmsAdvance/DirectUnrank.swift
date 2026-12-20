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
  guard k > 0 else { return index == 0 ? [] : nil }
  var remaining = index
  var start = 0
  var result: [Int] = []
  for left in (1..<k).reversed() {
    // 件数が残り順位を超えた枝に入る。飛ばす枝だけ正確な件数が要る。
    while start < n - left,
      let size = combinationCount(n - start - 1, left, upTo: remaining)
    {
      remaining -= size
      start += 1
    }
    guard start < n - left else { return nil }
    result.append(start)
    start += 1
  }
  // 最後の一段では各候補がちょうど 1 通り。
  guard remaining < n - start else { return nil }
  result.append(start + remaining)
  return result
}
