import Algorithms
import AlgorithmsExtra

// (astra) 直積と順列の順位は、各段で残っている候補数を基数にした混合基数表現。
private func appendingDigit(_ digit: Int, radix: Int, to rank: Int) -> Int? {
  guard 0 <= digit, digit < radix else { return nil }
  return Int(exactly: Int128(rank) * Int128(radix) + Int128(digit))
}

/// 直積の各軸の位置から 0 始まりの順位を求める。末尾の軸が最も速く進む。
/// 軸数・位置が不正、または順位が Int に収まらなければ nil。時間 O(k)。
public func rankProduct(_ widths: [Int], positions: [Int]) -> Int? {
  guard widths.count == positions.count else { return nil }
  return zip(widths, positions).maybeReduce(0) { rank, axis in
    let (width, position) = axis
    return appendingDigit(position, radix: width, to: rank)
  }
}

/// 0..<n から重複なく選んだ k 個の位置の辞書順順位を 0 始まりで返す。
/// 不正な位置・重複・順位の桁あふれなら nil。固定幅の Int では時間 O(k)、追加領域 O(1)。
public func rankPermutation(of n: Int, positions: [Int]) -> Int? {
  guard positions.count <= n else { return nil }
  // (astra) 0..<start はすでに順に使った。ここまでの順位は 0。
  let start = positions.indices.first { positions[$0] != $0 } ?? positions.count
  var used = [Int]()
  return positions[start...].maybeReduce(0) { rank, x in
    guard (start..<n).contains(x) else { return nil }
    let i = used.partitioningIndex { $0 >= x }
    guard i == used.count || used[i] != x else { return nil }
    let radix = n - start - used.count
    used.insert(x, at: i)
    return appendingDigit(x - start - i, radix: radix, to: rank)
  }
}

/// 0..<n から昇順に選んだ k 個の位置の辞書順順位を 0 始まりで返す。
/// 不正な位置・順序・順位の桁あふれなら nil。時間 O(k²)、追加領域 O(1)。
public func rankCombination(of n: Int, positions: [Int]) -> Int? {
  guard positions.count <= n else { return nil }
  return positions.indices.maybeReduce(0) { rank, i in
    let x = positions[i]
    let start = i == 0 ? 0 : positions[i - 1] + 1
    let k = positions.count - i
    guard start <= x, x <= n - k else { return nil }
    if x == start { return rank }
    // (astra) 最初の枝を飛ばせるなら、残る側の先頭の枝もそれ以下。
    guard let (first, all) = combinationCounts(n - start, taking: k, firstAtMost: Int.max - rank)
    else { return nil }
    if x == start + 1 { return rank + first }
    guard let rest = combinationBlock(n - x, taking: k) else { return nil }
    return Int(exactly: UInt128(rank) + (all - rest))
  }
}
