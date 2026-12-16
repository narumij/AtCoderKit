// 講座: Disjoint Sparse Table https://info.atcoder.jp/entry/algorithm_lectures/disjoint_sparse_table
//
// 講座との対応
// - 演算はモノイドの積 *。ただし単位元は使わない（空の区間は問わない）。
// - table(k)[i] は講座の table[k][i]。k は 0 ... K - 1。
// - §4.1、§4.3: a を 2^(k+1) の倍数、b = a + 2^(k+1)、境界 c = a + 2^k として
//     a <= i < c なら table[k][i] = Π_{i <= j < c} A_j（c から左へ伸ばした積）
//     c <= i < b なら table[k][i] = Π_{c <= j <= i} A_j（c から右へ伸ばした積）
// - §4.4 クエリ処理: 長さ 1 なら A_L。
//   それ以外は k = (L ⊕ (R - 1)) の最上位セットビットの位置として table[k][L] * table[k][R - 1]。
//   L と R - 1 は段 k の同じ [a, b) の左右に分かれ、境界 c をまたぐ。
// - §4.5: N が 2 のべき乗でなくても、[a, b) の切り方は 2 のべき乗の長さのまま変えない。
//   b と c が N を超えた分は切り捨てる。K は 2^K >= N を満たす最小の K。
//   c >= N となる [a, b) には右側が無く、左側の値はクエリで使われない。
//
// メモリ
// - 講座の table は K × N。ここでは A を先頭の行に足した (K + 1) × N を 1 回の確保に並べる。
//   どの行も N 個すべて埋まるので、解放は deinitialize と deallocate の 1 回ずつで済む。

/// Disjoint Sparse Table が使う演算。
///
/// `op` は結合的であること。べき等や可換である必要はなく、単位元も使わない。
public protocol DisjointSparseTableOperator {
  associatedtype S
  static func op(_ x: S, _ y: S) -> S
}

/// 更新のない列 A の区間積を、前計算 O(N log N)、クエリ O(1) で求める。
///
/// 区間は半開区間 [L, R)。区間どうしを重ねずに結合するので、和や文字列の連結にも使える。
public struct DisjointSparseTable<O: DisjointSparseTableOperator>: ~Copyable {
  public typealias S = O.S

  /// 元の列の長さ N。
  public let count: Int
  /// 行の数 K + 1（A の行と table[0] ... table[K - 1]）。
  @usableFromInline let rows: Int
  // 行 0 が A、行 k + 1 が table[k]
  @usableFromInline let storage: UnsafeMutablePointer<S>

  /// 講座の table[k] の先頭。table(k)[i] が table[k][i]。
  @inlinable
  func table(_ k: Int) -> UnsafeMutablePointer<S> {
    storage + (k + 1) * count
  }

  public init(_ a: [S]) {
    let n = a.count
    count = n
    let levels = n <= 1 ? 0 : Int.bitWidth - (n - 1).leadingZeroBitCount  // K
    rows = levels + 1
    storage = .allocate(capacity: rows * n)
    _ = UnsafeMutableBufferPointer(start: storage, count: n).initialize(from: a)
    for k in 0..<levels {
      let t = table(k)
      for lower in stride(from: 0, to: n, by: 1 << (k + 1)) {
        // 講座の [a, b) と境界 c。N を超えた分は切り捨てる（§4.5）
        let c = min(lower + (1 << k), n)
        let b = min(lower + (1 << (k + 1)), n)
        // a <= i < c: c から左へ Π_{i <= j < c} A_j
        (t + c - 1).initialize(to: a[c - 1])
        for i in stride(from: c - 2, through: lower, by: -1) {
          (t + i).initialize(to: O.op(a[i], t[i + 1]))
        }
        // c <= i < b: c から右へ Π_{c <= j <= i} A_j
        if c < b {
          (t + c).initialize(to: a[c])
          for i in (c + 1)..<b {
            (t + i).initialize(to: O.op(t[i - 1], a[i]))
          }
        }
      }
    }
  }

  deinit {
    storage.deinitialize(count: rows * count)
    storage.deallocate()
  }

  /// 区間 [L, R) の積。L < R であること。
  @inlinable
  public func prod(_ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l < r && r <= count)
    // §4.4 長さ 1 なら A_L
    if r - l == 1 { return storage[l] }
    // §4.4 k は L ⊕ (R - 1) の最上位セットビットの位置
    let k = Int.bitWidth - 1 - (l ^ (r - 1)).leadingZeroBitCount
    return O.op(table(k)[l], table(k)[r - 1])
  }

  /// `prod(range.lowerBound, range.upperBound)` と同じ。
  @inlinable
  public subscript(range: Range<Int>) -> S {
    prod(range.lowerBound, range.upperBound)
  }
}
