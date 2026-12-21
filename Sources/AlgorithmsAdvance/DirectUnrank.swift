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
    let positions = mixedRadixDigits(of: index, widths: (0..<k).lazy.map { n - $0 })
  else { return nil }
  // 使用済みの位置だけを昇順に持つ。領域は O(k)、位置の復元は合計 O(k²)。
  var used = [Int]()
  return positions.map { position in
    // used[i] より小さい未使用の値は used[i] - i 個。この個数は広義単調増加する。
    let i = used.indices.partitioningIndex { used[$0] - $0 > position }
    let value = position + i
    used.insert(value, at: i)
    return value
  }
}

/// 組合せの辞書順順位から k 個の位置を復元する。時間 O(k² log(n + 2))。
public func unrankCombination(of n: Int, taking k: Int, at index: Int) -> [Int]? {
  guard n >= 0, (0...n).contains(k), index >= 0 else { return nil }
  guard k > 0 else { return index == 0 ? [] : nil }
  typealias Cursor = (start: Int, remaining: Int)
  return (0..<k).reversed().maybeTransduce(Cursor(0, index)) { cursor, left -> (Cursor, Int)? in
    let (start, remaining) = cursor
    // 最後の一段では各候補がちょうど 1 通り。
    if left == 0 {
      guard remaining < n - start else { return nil }
      let x = start + remaining
      return ((x + 1, 0), x)
    }
    let k = left + 1
    // 先頭の枝だけで残り順位を覆うなら、総数を計算せずに進める。
    guard let total = combinationBlock(n - start, taking: k, firstAtMost: remaining) else {
      return ((start + 1, remaining), start)
    }
    guard UInt128(remaining) < total else { return nil }
    // 後ろに残す件数が初めて目標を下回る候補を選ぶ。
    // 候補を進めると先頭の枝は増えないので、以下の二項係数は必ず求まる。
    let target = total - UInt128(remaining)
    let x = ((start + 1)..<(n - left)).partitioningIndex { candidate in
      combinationBlock(n - candidate - 1, taking: k)! < target
    }
    let next = Int(combinationBlock(n - x, taking: k)! - target)
    return ((x + 1, next), x)
  }?.outputs
}
