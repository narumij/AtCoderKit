import Algorithms

/// 0 以上の整数列に対し、区間内の順位に関する問い合わせを O(log 値の上限) で求める。
///
/// 区間は半開区間 [l, r)。値の上限ビット数を B として、前計算 O(N B)、メモリ約 N B ビット。
public struct WaveletMatrix {

  /// 1 ビットずつの列と、その先頭からの 1 の個数。
  @usableFromInline
  struct BitVector {
    @usableFromInline var words: [UInt64]
    /// cumulative[w] は words[0..<w] の 1 の個数。
    @usableFromInline var cumulative: [Int]

    init(_ bits: some Sequence<Bool>, count n: Int) {
      // rank1(n) で words[n >> 6] を読むので、n が 64 の倍数でも 1 語余分に持つ
      words = [UInt64](repeating: 0, count: n >> 6 + 1)
      for (i, bit) in bits.enumerated() where bit {
        words[i >> 6] |= 1 << UInt64(i & 63)
      }
      cumulative = Array(words.reductions(0) { $0 + $1.nonzeroBitCount })
    }

    /// [0, i) の 1 の個数。
    @inlinable
    func rank1(_ i: Int) -> Int {
      let mask: UInt64 = (1 << UInt64(i & 63)) &- 1
      return cumulative[i >> 6] + (words[i >> 6] & mask).nonzeroBitCount
    }
  }

  /// 元の列の長さ。
  public let count: Int
  /// 値のビット数。値は 0 ..< 2^bitWidth に収まる。
  public let bitWidth: Int
  // levels[h] は上から見て h ビット目（値のビット位置 bitWidth - 1 - h）で並べ替える段
  @usableFromInline let levels: [BitVector]
  // zeros[h] は段 h で 0 だった要素の個数。0 の要素は前、1 の要素は後ろへ安定に移る
  @usableFromInline let zeros: [Int]

  /// 値はすべて 0 以上であること。
  public init(_ values: [Int]) {
    precondition(values.allSatisfy { $0 >= 0 })
    count = values.count
    bitWidth = Int.bitWidth - (values.max() ?? 0).leadingZeroBitCount
    var current = values
    var levels: [BitVector] = []
    var zeros: [Int] = []
    for shift in stride(from: bitWidth - 1, through: 0, by: -1) {
      let bits = current.lazy.map { $0 >> shift & 1 == 1 }
      levels.append(BitVector(bits, count: count))
      // 0 の要素を前、1 の要素を後ろへ。どちらも元の順序を保つ
      let next = current.filter { $0 >> shift & 1 == 0 } + current.filter { $0 >> shift & 1 == 1 }
      zeros.append(count - levels.last!.rank1(count))
      current = next
    }
    self.levels = levels
    self.zeros = zeros
  }

  /// 区間 [l, r) を昇順に並べたときの k 番目（0 始まり）の値。0 <= k < r - l であること。
  public func kthSmallest(_ l: Int, _ r: Int, _ k: Int) -> Int {
    precondition(0 <= l && l <= r && r <= count && 0 <= k && k < r - l)
    var (l, r, k) = (l, r, k)
    var value = 0
    for h in 0..<bitWidth {
      let (l1, r1) = (levels[h].rank1(l), levels[h].rank1(r))
      let zeroCount = (r - l) - (r1 - l1)
      value <<= 1
      if k < zeroCount {
        (l, r) = (l - l1, r - r1)
      } else {
        k -= zeroCount
        value |= 1
        (l, r) = (zeros[h] + l1, zeros[h] + r1)
      }
    }
    return value
  }

  /// 区間 [l, r) のうち、値が upper 未満の要素の個数。
  public func countLess(_ l: Int, _ r: Int, than upper: Int) -> Int {
    precondition(0 <= l && l <= r && r <= count)
    if upper <= 0 { return 0 }
    if upper >> bitWidth != 0 { return r - l }
    var (l, r) = (l, r)
    var result = 0
    for h in 0..<bitWidth {
      let (l1, r1) = (levels[h].rank1(l), levels[h].rank1(r))
      if upper >> (bitWidth - 1 - h) & 1 == 1 {
        // このビットが 0 の要素はすべて upper 未満
        result += (r - l) - (r1 - l1)
        (l, r) = (zeros[h] + l1, zeros[h] + r1)
      } else {
        (l, r) = (l - l1, r - r1)
      }
    }
    return result
  }
}
