import Algorithms
import AlgorithmsExtra

/// 直積の各軸の位置から 0 始まりの順位を求める。末尾の軸が最も速く進む。
/// 軸数・位置が不正、または順位が Int に収まらなければ nil。時間 O(k)。
public func rankProduct(_ widths: [Int], positions: [Int]) -> Int? {
  guard widths.count == positions.count else { return nil }
  return zip(widths, positions).compactReduce(0) { rank, axis in
    let (width, position) = axis
    guard position >= 0, position < width else { return nil }
    let (base, overflow) = rank.multipliedReportingOverflow(by: width)
    guard !overflow else { return nil }
    let (next, carry) = base.addingReportingOverflow(position)
    return carry ? nil : next
  }
}

/// 0..<n から重複なく選んだ k 個の位置の辞書順順位を 0 始まりで返す。
/// 不正な位置・重複・順位の桁あふれなら nil。時間 O(k²)、追加領域 O(k)。
public func rankPermutation(of n: Int, positions: [Int]) -> Int? {
  guard positions.count <= n else { return nil }
  let result = positions.compactTransduce([Int]()) { used, x -> Int? in
    guard (0..<n).contains(x) else { return nil }
    let i = used.partitioningIndex { $0 >= x }
    guard i == used.count || used[i] != x else { return nil }
    used.insert(x, at: i)
    return x - i
  }
  guard let result else { return nil }
  return rankProduct(positions.indices.map { n - $0 }, positions: result.outputs)
}

/// 0..<n から昇順に選んだ k 個の位置の辞書順順位を 0 始まりで返す。
/// 不正な位置・順序・順位の桁あふれなら nil。時間 O(k²)、追加領域 O(1)。
public func rankCombination(of n: Int, positions: [Int]) -> Int? {
  guard positions.count <= n else { return nil }
  var start = 0
  return positions.enumerated().compactReduce(0) { rank, pair in
    let (i, x) = pair
    let k = positions.count - i
    guard start <= x, x <= n - k else { return nil }
    defer { start = x + 1 }
    if x == start { return rank }
    // 最初の枝を飛ばせるなら、残る側の先頭の枝もそれ以下。
    guard let all = combinationBlock(n - start, taking: k),
          let rest = combinationBlock(n - x, taking: k) else { return nil }
    return Int(exactly: UInt128(rank) + (all - rest))
  }
}
