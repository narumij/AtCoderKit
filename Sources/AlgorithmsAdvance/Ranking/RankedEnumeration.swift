import Algorithms
import AlgorithmsExtra

// (astra) sizes[d] は末尾 d 段の選び方の総数。空の末尾は 1 通り。
@inlinable
internal func suffixProducts(_ widths: some BidirectionalCollection<Int>) -> [Int]? {
  widths.reversed().maybeReductions(1) { count, width in
    let (next, overflow) = count.multipliedReportingOverflow(by: width)
    return overflow ? nil : next
  }
}

/// Ranks length-`k` permutations of positions in `0..<n` in lexicographic order.
///
/// Returns `nil` unless `0 <= k <= n` and the count fits in `Int`.
/// Each branch stores only its selected prefix. Expanding a prefix of length
/// d takes O(n * (d + 1)) time. For large n, prefer rankPermutation or
/// unrankPermutation to avoid materializing sibling branches.
@inlinable
public func rankedPermutations(of n: Int, taking k: Int) -> RankedPaths<[Int], Int>? {
  guard n >= 0, (0...n).contains(k) else { return nil }
  guard let sizes = suffixProducts((0..<k).lazy.map { n - $0 }) else { return nil }
  return RankedPaths(root: [], endings: { $0.count == k ? 1 : 0 }) { prefix in
    let left = k - prefix.count
    guard left > 0 else { return [] }
    return (0..<n).compactMap { key in
      guard !prefix.contains(key) else { return nil }
      return (key, prefix + [key], sizes[left - 1])
    }
  }
}

// (astra) 0 <= k <= n のとき、上限以下なら正確な件数を、超えたら nil を返す。
// (astra) 各段の値は単調に増える。乗算前の値は Int.max 以下なので積は UInt128 に収まる。
@inlinable
internal func combinationCount(_ n: Int, _ k: Int, upTo limit: Int) -> Int? {
  guard limit >= 1 else { return nil }
  return (0..<min(k, n - k)).maybeReduce(1) { count, i in
    let next = UInt128(count) * UInt128(n - i) / UInt128(i + 1)
    return next <= UInt128(limit) ? Int(next) : nil
  }
}

/// Ranks increasing selections of `k` positions in `0..<n` in lexicographic order.
///
/// Returns `nil` unless `0 <= k <= n` and the count fits in `Int`.
@inlinable
public func rankedCombinations(of n: Int, taking k: Int) -> RankedPaths<(start: Int, left: Int), Int>? {
  guard n >= 0, (0...n).contains(k) else { return nil }
  // (astra) Choosing i leaves C(n - i - 1, left - 1) completions.
  guard combinationCount(n, k, upTo: Int.max) != nil else { return nil }
  return RankedPaths(root: (start: 0, left: k), endings: { $0.left == 0 ? 1 : 0 }) { state in
    guard state.left > 0 else { return [] }
    // (astra) The last branch has one completion. Moving left raises m by one:
    // (astra) C(m, r) = C(m - 1, r) * m / (m - r).
    let r = state.left - 1
    let last = n - state.left
    typealias Branch = RankedPaths<(start: Int, left: Int), Int>.Branch
    let final: Branch = (last, (last + 1, r), 1)
    var branches = (state.start..<last).reversed().reductions(final) { previous, i in
      let m = n - i - 1
      let count = UInt128(previous.count) * UInt128(m) / UInt128(m - r)
      return (i, (i + 1, r), Int(count))
    }
    branches.reverse()
    return branches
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

// (astra) k >= 1。先頭の枝 C(n-1,k-1) が Int に収まるときだけ C(n,k) を求める。
// (astra) 先に n を掛けても Int.max² 以下。総数そのものは Int.max を超えてよい。
internal func combinationBlock(_ n: Int, taking k: Int) -> UInt128? {
  combinationCounts(n, taking: k, firstAtMost: Int.max)?.total
}

internal func combinationCounts(
  _ n: Int, taking k: Int, firstAtMost limit: Int
) -> (first: Int, total: UInt128)? {
  guard n >= k else { return (0, 0) }
  guard let first = combinationCount(n - 1, k - 1, upTo: limit) else { return nil }
  return (first, UInt128(first) * UInt128(n) / UInt128(k))
}
