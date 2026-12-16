/// 0 以上の整数列に対し、区間内の順位に関する問い合わせを O(log 値の上限) で求める。
///
/// 区間は半開区間 [l, r)。値の上限ビット数を B として、前計算 O(N B)、メモリ約 N B ビット。
public struct WaveletMatrix: ~Copyable {

  // 各段のビット列を 64 ビットずつの Block に分け、語と「その語より前の 1 の個数」を並べて持つ。
  // rank1 で読む 2 つの値が隣り合う。全段の Block を 1 回の確保で並べ、deinit で解放する。
  // Block は整数だけなので後始末（deinitialize）は要らない。
  //
  // swift-collections の BitArray は使わない。
  // rank1 は 64 ビットの語ごとに nonzeroBitCount を取る必要があるが、
  // BitArray は語の配列を公開しておらず（_storage は internal）、範囲の 1 を数える API も無い。

  @usableFromInline
  struct Block {
    @usableFromInline var word: UInt64
    /// 同じ段でこの語より前にある 1 の個数。
    @usableFromInline var before: Int
  }

  /// 元の列の長さ。
  public let count: Int
  /// 値のビット数。値は 0 ..< 2^bitWidth に収まる。
  public let bitWidth: Int
  // 1 段あたりの Block 数。rank1(h, count) で count >> 6 番目を読むので、64 の倍数でも 1 個余分に持つ
  @usableFromInline let blocksPerLevel: Int
  // 段 h の Block は blocks[h * blocksPerLevel ..< (h + 1) * blocksPerLevel]。
  // 段 h は上から見て h ビット目（値のビット位置 bitWidth - 1 - h）で並べ替える
  @usableFromInline let blocks: UnsafeMutablePointer<Block>
  // zeros[h] は段 h で 0 だった要素の個数。0 の要素は前、1 の要素は後ろへ安定に移る
  @usableFromInline let zeros: UnsafeMutablePointer<Int>

  /// 値はすべて 0 以上であること。
  public init(_ values: [Int]) {
    precondition(values.allSatisfy { $0 >= 0 })
    count = values.count
    bitWidth = Int.bitWidth - (values.max() ?? 0).leadingZeroBitCount
    blocksPerLevel = count >> 6 + 1
    blocks = .allocate(capacity: bitWidth * blocksPerLevel)
    blocks.initialize(repeating: Block(word: 0, before: 0), count: bitWidth * blocksPerLevel)
    zeros = .allocate(capacity: bitWidth)
    // 並べ替えの途中の列は構築中だけ使う
    var current = values
    for h in 0..<bitWidth {
      let shift = bitWidth - 1 - h
      let level = blocks + h * blocksPerLevel
      for (i, x) in current.enumerated() where x >> shift & 1 == 1 {
        level[i >> 6].word |= 1 << UInt64(i & 63)
      }
      var ones = 0
      for w in 0..<blocksPerLevel {
        level[w].before = ones
        ones += level[w].word.nonzeroBitCount
      }
      (zeros + h).initialize(to: count - ones)
      // 0 の要素を前、1 の要素を後ろへ。どちらも元の順序を保つ
      current = current.filter { $0 >> shift & 1 == 0 } + current.filter { $0 >> shift & 1 == 1 }
    }
  }

  deinit {
    blocks.deallocate()
    zeros.deallocate()
  }

  /// 段 h の [0, i) の 1 の個数。
  @inlinable
  func rank1(_ h: Int, _ i: Int) -> Int {
    let block = blocks[h * blocksPerLevel + i >> 6]
    let mask: UInt64 = (1 << UInt64(i & 63)) &- 1
    return block.before + (block.word & mask).nonzeroBitCount
  }

  /// 区間 [l, r) を昇順に並べたときの k 番目（0 始まり）の値。0 <= k < r - l であること。
  public func kthSmallest(_ l: Int, _ r: Int, _ k: Int) -> Int {
    precondition(0 <= l && l <= r && r <= count && 0 <= k && k < r - l)
    var (l, r, k) = (l, r, k)
    var value = 0
    for h in 0..<bitWidth {
      let (l1, r1) = (rank1(h, l), rank1(h, r))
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
      let (l1, r1) = (rank1(h, l), rank1(h, r))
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
