import AlgorithmsExtra

// sizes[d] は末尾 d 段の選び方の総数。空の末尾は 1 通り。
@inlinable
internal func suffixProducts(_ widths: some BidirectionalCollection<Int>) -> [Int]? {
  widths.reversed().compactReductions(1) { count, width in
    let (next, overflow) = count.multipliedReportingOverflow(by: width)
    return overflow ? nil : next
  }
}

/// Ranks length-`k` permutations of positions in `0..<n` in lexicographic order.
///
/// Returns `nil` unless `0 <= k <= n` and the count fits in `Int`.
/// Each step copies the remaining positions for each possible choice.
@inlinable
public func rankedPermutations(of n: Int, taking k: Int) -> RankedPaths<[Int], Int>? {
  guard n >= 0, (0...n).contains(k) else { return nil }
  guard let sizes = suffixProducts((0..<k).lazy.map { n - $0 }) else { return nil }
  return RankedPaths(root: Array(0..<n), endings: { $0.count == n - k ? 1 : 0 }) { available in
    let left = available.count - (n - k)
    guard left > 0 else { return [] }
    return available.indices.map { i in
      var next = available
      let key = next.remove(at: i)
      return (key, next, sizes[left - 1])
    }
  }
}

// 0 <= k <= n のとき、上限以下なら正確な件数を、超えたら nil を返す。
// 各段の値は単調に増える。乗算前の値は Int.max 以下なので積は UInt128 に収まる。
@inlinable
internal func combinationCount(_ n: Int, _ k: Int, upTo limit: Int) -> Int? {
  guard limit >= 1 else { return nil }
  var count: UInt128 = 1
  for i in 0..<min(k, n - k) {
    count = count * UInt128(n - i) / UInt128(i + 1)
    if count > UInt128(limit) { return nil }
  }
  return Int(count)
}

/// Ranks increasing selections of `k` positions in `0..<n` in lexicographic order.
///
/// Returns `nil` unless `0 <= k <= n` and the count fits in `Int`.
@inlinable
public func rankedCombinations(of n: Int, taking k: Int) -> RankedPaths<(start: Int, left: Int), Int>? {
  guard n >= 0, (0...n).contains(k) else { return nil }
  // Choosing i leaves C(n - i - 1, left - 1) completions.
  guard combinationCount(n, k, upTo: Int.max) != nil else { return nil }
  return RankedPaths(root: (start: 0, left: k), endings: { $0.left == 0 ? 1 : 0 }) { state in
    guard state.left > 0 else { return [] }
    return (state.start...(n - state.left)).map { i in
      (i, (i + 1, state.left - 1), combinationCount(n - i - 1, state.left - 1, upTo: Int.max)!)
    }
  }
}

/// Ranks Cartesian product positions, with the last axis advancing fastest.
///
/// An empty list of widths yields one empty path. A zero width yields no paths.
/// Returns `nil` for negative widths or if the product exceeds `Int.max`.
@inlinable
public func rankedProduct(_ widths: [Int]) -> RankedPaths<Int, Int>? {
  guard widths.allSatisfy({ $0 >= 0 }) else { return nil }
  if widths.contains(0) {
    return RankedPaths(root: 0, endings: { _ in 0 }, branches: { _ in [] })
  }
  guard let sizes = suffixProducts(widths) else { return nil }
  return RankedPaths(root: 0, endings: { $0 == widths.count ? 1 : 0 }) { i in
    let left = widths.count - i
    guard left > 0 else { return [] }
    return (0..<widths[i]).map { ($0, i + 1, sizes[left - 1]) }
  }
}

// k >= 1。先頭の枝 C(n-1,k-1) が Int に収まるときだけ C(n,k) を求める。
// 先に n を掛けても Int.max² 以下。総数そのものは Int.max を超えてよい。
internal func combinationBlock(_ n: Int, taking k: Int, firstAtMost limit: Int = Int.max) -> UInt128? {
  guard n >= k else { return 0 }
  guard let first = combinationCount(n - 1, k - 1, upTo: limit) else { return nil }
  return UInt128(first) * UInt128(n) / UInt128(k)
}
