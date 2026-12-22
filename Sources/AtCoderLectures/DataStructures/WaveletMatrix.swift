// (claude) 講座: Wavelet Matrix（基礎） https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_basic
//
// (claude) 講座との対応
// (claude) - 値は 0 以上 2^H - 1 以下（H は講座と同じ記号。ここでは `height`）。
// (claude) - 高さ h の段は、値のビット 2^h で並べ替える。構築は講座と同じく h = H - 1 から 0 へ。
// (claude) - 段 h の 0/1 列の累積和 rank(i)（[0, i) の 1 の個数）は §6 の方法で持つ。
// (claude)   64 ビットごとに区切り、区切りまでの 1 の個数と、区切り内の語の popcount を足す。
// (claude)   §5 の実装例のように長さ N + 1 の累積和を段ごとに持つより、メモリが約 1/64 になる。
// (claude) - c0 は段 h の 0 の個数（講座の c₀）。
// (claude) - 区間 [L, R) から子への移り方は §5.3 の式そのまま。
// (claude)     a₀, a₁ = [0, L) の 0 と 1 の個数、b₀, b₁ = [0, R) の 0 と 1 の個数として
// (claude)     左の子（ビット 0）: [a₀, b₀)、右の子（ビット 1）: [c₀ + a₁, c₀ + b₁)
// (claude) - kthSmallest は §5.3 の問題 1（昇順 k 番目）。countLess は §3.3 の「a 未満の要素の個数」。
//
// (claude) メモリ
// (claude) - 全段の区切りを 1 回の確保で並べ、deinit で解放する。中身は整数だけなので後始末は要らない。
// (claude) - swift-collections の BitArray は使わない。
// (claude)   rank は 64 ビットの語ごとに nonzeroBitCount を取る必要があるが、
// (claude)   BitArray は語の配列を公開しておらず（_storage は internal）、範囲の 1 を数える API も無い。

/// 0 以上の整数列に対し、区間内の順位に関する問い合わせを O(H) で求める。
///
/// 区間は半開区間 [L, R)。前計算 O(N H)。
public struct WaveletMatrix: ~Copyable {

  /// 0/1 列の 64 ビット分と、その手前までの 1 の個数。
  @usableFromInline
  struct Block {
    @usableFromInline var word: UInt64
    /// 同じ段で、この語より前にある 1 の個数。講座 §6 の rank(64j)。
    @usableFromInline var rankBefore: Int

    @inlinable
    init(word: UInt64, rankBefore: Int) {
      self.word = word
      self.rankBefore = rankBefore
    }
  }

  /// 元の列の長さ N。
  public let count: Int
  /// 値のビット数 H。値は 0 ..< 2^H に収まる。
  public let height: Int
  // (claude) 1 段あたりの区切りの数。rank(count) で count >> 6 番目を読むので、64 の倍数でも 1 個余分に持つ
  @usableFromInline let blocksPerLevel: Int
  // (claude) 高さ h の段の区切りは blocks[h * blocksPerLevel ..< (h + 1) * blocksPerLevel]
  @usableFromInline let blocks: UnsafeMutablePointer<Block>
  // (claude) c0[h] は高さ h の段の 0 の個数（講座の c₀）
  @usableFromInline let c0: UnsafeMutablePointer<Int>

  /// 値はすべて 0 以上であること。
  @inlinable
  public init(_ values: [Int]) {
    assert(values.allSatisfy { $0 >= 0 })
    count = values.count
    height = Int.bitWidth &- (values.max() ?? 0).leadingZeroBitCount
    blocksPerLevel = (count >> 6) &+ 1
    blocks = .allocate(capacity: height &* blocksPerLevel)
    c0 = .allocate(capacity: height)
    // (claude) 高さ h + 1 の列 A から高さ h の列を作る（講座 §5.4 の構築と同じ順）。A は構築中だけ使う
    var a = values
    var b = values
    for h in (0..<height).reversed() {
      let level = blocks + h &* blocksPerLevel
      // (astra) 64 個ごとにビット列を組み立て、直前までの 1 の個数と一緒に格納する。
      var ones = 0
      for j in 0..<blocksPerLevel {
        var word: UInt64 = 0
        let start = j &* 64
        for i in start..<min(start &+ 64, count) {
          word |= UInt64((a[i] >> h) & 1) << (i &- start)
        }
        (level + j).initialize(to: Block(word: word, rankBefore: ones))
        ones &+= word.nonzeroBitCount
      }
      (c0 + h).initialize(to: count &- ones)
      if h == 0 { break }
      // (claude) 0 の要素を前、1 の要素を後ろへ。どちらも元の順序を保つ
      var left = 0
      var right = count &- ones
      for x in a {
        let bit = (x >> h) & 1
        b[bit == 0 ? left : right] = x
        left &+= 1 &- bit
        right &+= bit
      }
      swap(&a, &b)
    }
  }

  deinit {
    blocks.deallocate()
    c0.deallocate()
  }

  /// 高さ h の段の rank(i)。[0, i) の 1 の個数（講座 §6）。
  @inlinable
  func rank(_ h: Int, _ i: Int) -> Int {
    let block = blocks[h &* blocksPerLevel &+ (i >> 6)]
    let mask: UInt64 = (1 << UInt64(i & 63)) &- 1
    return block.rankBefore &+ (block.word & mask).nonzeroBitCount
  }

  /// 区間 [L, R) を昇順に並べたときの k 番目（0 始まり）の値。0 <= k < R - L であること。
  ///
  /// 講座 §5.3 の問題 1。根から、k 番目がある側の子へ降りる。
  @inlinable
  public func kthSmallest(_ l: Int, _ r: Int, _ k: Int) -> Int {
    precondition(0 <= l && l <= r && r <= count && 0 <= k && k < r - l)
    var (l, r, k) = (l, r, k)
    var value = 0
    for h in stride(from: height &- 1, through: 0, by: -1) {
      let (a1, b1) = (rank(h, l), rank(h, r))
      let (a0, b0) = (l &- a1, r &- b1)
      if k < b0 &- a0 {
        // (claude) 左の子（このビットが 0）に k 番目がある
        (l, r) = (a0, b0)
      } else {
        // (claude) 右の子（このビットが 1）。左の子の個数だけ k を減らす
        k &-= b0 &- a0
        value |= 1 << h
        (l, r) = (c0[h] &+ a1, c0[h] &+ b1)
      }
    }
    return value
  }

  /// 区間 [L, R) のうち、値が upper 未満の要素の個数。
  ///
  /// 講座 §3.3 の「a 未満の要素の個数」。upper のビットが 1 の段では、左の子（0）は丸ごと upper 未満。
  @inlinable
  public func countLess(_ l: Int, _ r: Int, than upper: Int) -> Int {
    precondition(0 <= l && l <= r && r <= count)
    if upper <= 0 { return 0 }
    if upper >> height != 0 { return r &- l }
    var (l, r) = (l, r)
    var result = 0
    for h in stride(from: height &- 1, through: 0, by: -1) {
      if l == r { break }
      let (a1, b1) = (rank(h, l), rank(h, r))
      let (a0, b0) = (l &- a1, r &- b1)
      if upper >> h & 1 == 1 {
        result &+= b0 &- a0
        (l, r) = (c0[h] &+ a1, c0[h] &+ b1)
      } else {
        (l, r) = (a0, b0)
      }
    }
    return result
  }
}
