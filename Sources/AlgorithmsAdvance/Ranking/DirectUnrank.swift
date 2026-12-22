import Algorithms
import AlgorithmsExtra

/// 末尾の軸から余りを取り、直積の総数や各軸の候補配列を作らずに位置を求める。
public func unrankProduct(_ widths: [Int], at index: Int) -> [Int]? {
  mixedRadixDigits(of: index, widths: widths)
}

private func mixedRadixDigits(of index: Int, widths: some BidirectionalCollection<Int>) -> [Int]? {
  guard index >= 0 else { return nil }
  let digits = widths.reversed().maybeTransduce(index) { quotient, width -> (Int, Int)? in
    guard width > 0 else { return nil }
    return quotient.quotientAndRemainder(dividingBy: width)
  }
  guard var digits, digits.accumulator == 0 else { return nil }
  digits.outputs.reverse()
  return digits.outputs
}

/// 順列の各段の選択肢は n, n-1, ... 個。同じ段ではどの枝も同じ件数を持つ。
public func unrankPermutation(of n: Int, taking k: Int, at index: Int) -> [Int]? {
  guard n >= 0, (0...n).contains(k),
    var positions = mixedRadixDigits(of: index, widths: (0..<k).lazy.map { n - $0 })
  else { return nil }
  // (astra) 先頭の 0 は順に 0, 1, ... を選ぶ。残りの桁だけで使用済み位置を管理する。
  // (astra) 残りが m 桁なら順位は (m - 1)! 以上。64 ビットの Int では m <= 21。
  let start = positions.firstIndex { $0 != 0 } ?? k
  for i in 0..<start { positions[i] = i }
  var used = [Int]()
  for j in start..<k {
    let position = start + positions[j]
    // (astra) used[i] より小さい未使用の値は used[i] - start - i 個。
    let i = used.indices.partitioningIndex { used[$0] - $0 > position }
    let value = position + i
    used.insert(value, at: i)
    positions[j] = value
  }
  return positions
}

/// 組合せの辞書順順位から k 個の位置を復元する。時間 O(k² log(n + 2))。
public func unrankCombination(of n: Int, taking k: Int, at index: Int) -> [Int]? {
  guard n >= 0, (0...n).contains(k), index >= 0 else { return nil }
  guard k > 0 else { return index == 0 ? [] : nil }
  typealias Cursor = (start: Int, remaining: Int)
  return (0..<k).reversed().maybeTransduce(Cursor(0, index)) { cursor, left -> (Cursor, Int)? in
    let (start, remaining) = cursor
    // (astra) 最後の一段では各候補がちょうど 1 通り。
    if left == 0 {
      guard remaining < n - start else { return nil }
      let x = start + remaining
      return ((x + 1, 0), x)
    }
    // (astra) 選ばない位置が一つ以上あれば、先頭の枝は C(n-start-1, left) >= n-start-1。
    if start < n - left - 1 && remaining < n - start - 1 {
      return ((start + 1, remaining), start)
    }
    let k = left + 1
    // (astra) 先頭の枝だけで残り順位を覆うなら、総数を計算せずに進める。
    guard let (first, total) = combinationCounts(n - start, taking: k, firstAtMost: remaining) else {
      return ((start + 1, remaining), start)
    }
    guard UInt128(remaining) < total else { return nil }
    // (astra) 後ろに残す件数が初めて目標を下回る候補を選ぶ。
    // (astra) 候補を進めると先頭の枝は増えないので、以下の二項係数は必ず求まる。
    let target = total - UInt128(remaining)
    // (astra) 最大でも各枝 first 件なので、少なくとも remaining / first 本は飛ばせる。
    let lower = start + remaining / first
    // (astra) 先頭を除いた枝にも、件数の平均から求めた上限を適用できる。
    let afterFirst = remaining - first
    let width = n - left - start - 1
    let upper = start + 1 + Int(UInt128(afterFirst) * UInt128(width) / (total - UInt128(first)))
    let x = (lower..<upper).partitioningIndex { candidate in
      combinationBlock(n - candidate - 1, taking: k)! < target
    }
    if x == start + 1 { return ((x + 1, afterFirst), x) }
    let next = Int(combinationBlock(n - x, taking: k)! - target)
    return ((x + 1, next), x)
  }?.outputs
}
