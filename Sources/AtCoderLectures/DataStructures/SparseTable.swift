// (claude) 講座: スパーステーブル https://info.atcoder.jp/entry/algorithm_lectures/sparse_table
//
// (claude) 講座との対応
// (claude) - 演算は §5.1 の「べき等モノイド」の積 *。ただし単位元は使わない（空の区間は問わない）。
// (claude) - table(k)[i] は講座の table[k][i]。区間 [i, i + 2^k) の積で、0 <= i <= N - 2^k。
// (claude)   k は 0 ... K。K は 2^K <= N を満たす最大の非負整数。
// (claude) - §4.1 事前計算: table[0][i] = A_i、table[k + 1][i] = table[k][i] * table[k][i + 2^k]
// (claude) - §4.2 クエリ処理: k = ⌊log₂(R - L)⌋ として table[k][L] * table[k][R - 2^k]
// (claude) - §4.3 の k の求め方は「方法 2」（最上位セットビットを組み込みの命令で求める）。
// (claude)   Swift では Int.bitWidth - 1 - n.leadingZeroBitCount。
//
// (claude) メモリ
// (claude) - 講座の table は段ごとの配列だが、ここでは全段を 1 回の確保に隙間なく並べる。
// (claude)   段 k の長さは N - 2^k + 1 なので、段 k の先頭位置は
// (claude)     Σ_{j<k} (N - 2^j + 1) = k(N + 1) - (2^k - 1)
// (claude) - 確保した領域は端から端まで初期化済みなので、解放は deinitialize と deallocate の 1 回ずつで済む。

/// 更新のない列 A の区間積を、前計算 O(N log N)、クエリ O(1) で求める。
///
/// 区間は半開区間 [L, R)。
///
/// 2 区間が重なるため、`op` は結合則に加えてべき等性（`op(x, x) == x`）を満たすこと。
/// min、max、gcd、ビット積、ビット和に使える。和や積には使えない。
public struct SparseTable<O: RangeQueryOperator>: ~Copyable {
  public typealias S = O.S

  /// 元の列の長さ N。
  public let count: Int
  /// 段の数 K + 1。N = 0 なら 0。
  @usableFromInline let levels: Int
  @usableFromInline let storage: UnsafeMutablePointer<S>

  /// 段の数が levels のときの全要素数。
  @inlinable
  static func storageCount(count n: Int, levels: Int) -> Int {
    levels * (n + 1) - ((1 << levels) - 1)
  }

  /// 講座の table[k] の先頭。table(k)[i] が table[k][i]。
  @inlinable
  func table(_ k: Int) -> UnsafeMutablePointer<S> {
    storage + (k * (count + 1) - ((1 << k) - 1))
  }

  @inlinable
  public init(_ a: [S]) {
    let n = a.count
    count = n
    levels = n == 0 ? 0 : Int.bitWidth - n.leadingZeroBitCount
    storage = .allocate(capacity: Self.storageCount(count: n, levels: levels))
    // (claude) §4.1 table[0][i] = A_i
    _ = UnsafeMutableBufferPointer(start: table(0), count: n).initialize(from: a)
    // (claude) §4.1 table[k + 1][i] = table[k][i] * table[k][i + 2^k]
    for k in stride(from: 0, to: levels - 1, by: 1) {
      for i in 0...(n - (1 << (k + 1))) {
        (table(k + 1) + i).initialize(to: O.op(table(k)[i], table(k)[i + (1 << k)]))
      }
    }
  }

  deinit {
    storage.deinitialize(count: Self.storageCount(count: count, levels: levels))
    storage.deallocate()
  }

  /// 区間 [L, R) の積。L < R であること。
  ///
  /// 講座 §4.2。長さ 2^k の 2 区間 [L, L + 2^k) と [R - 2^k, R) が、重なりながら [L, R) を覆う。
  @inlinable
  public func prod(_ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l < r && r <= count)
    // (claude) §4.3 方法 2: k = ⌊log₂(R - L)⌋ は R - L の最上位セットビットの位置
    let k = Int.bitWidth - 1 - (r - l).leadingZeroBitCount
    return O.op(table(k)[l], table(k)[r - (1 << k)])
  }

  /// `prod(range.lowerBound, range.upperBound)` と同じ。
  @inlinable
  public subscript(range: Range<Int>) -> S {
    prod(range.lowerBound, range.upperBound)
  }
}
