/// スパーステーブルが使う演算。
///
/// `op` は結合的で、べき等（op(x, x) == x）であること。可換である必要はない。
/// 例: min、max、gcd、ビット積、ビット和。和や積はべき等でないので使えない。
public protocol SparseTableOperator {
  associatedtype S
  static func op(_ x: S, _ y: S) -> S
}

/// 更新のない列の区間積を、前計算 O(N log N)、問い合わせ O(1) で求める。
///
/// 区間は半開区間 [l, r)。
public struct SparseTable<O: SparseTableOperator>: ~Copyable {
  public typealias S = O.S

  // 段 k は長さ 2^k の区間 [i, i + 2^k) の積を、i = 0 ... n - 2^k の n - 2^k + 1 個持つ。
  // 全段を 1 つの領域に隙間なく並べる。段 k の先頭位置は
  //   Σ_{j<k} (n - 2^j + 1) = k(n + 1) - (2^k - 1)
  // 領域全体が初期化済みなので、解放は deinitialize と deallocate の 1 回ずつで済む。

  /// 元の列の長さ。
  public let count: Int
  @usableFromInline let levels: Int
  @usableFromInline let storage: UnsafeMutablePointer<S>

  /// 段数 L のときの全要素数。
  @inlinable
  static func storageCount(count n: Int, levels: Int) -> Int {
    levels * (n + 1) - ((1 << levels) - 1)
  }

  /// 段 k の先頭。
  @inlinable
  func level(_ k: Int) -> UnsafeMutablePointer<S> {
    storage + (k * (count + 1) - ((1 << k) - 1))
  }

  public init(_ elements: [S]) {
    let n = elements.count
    count = n
    // 2^k <= n となる k は 0 ... ⌊log₂ n⌋。n = 0 なら段は無い。
    levels = n == 0 ? 0 : Int.bitWidth - n.leadingZeroBitCount
    storage = .allocate(capacity: Self.storageCount(count: n, levels: levels))
    _ = UnsafeMutableBufferPointer(start: storage, count: n).initialize(from: elements)
    for k in stride(from: 1, to: levels, by: 1) {
      let previous = level(k - 1)
      let current = level(k)
      let half = 1 << (k - 1)
      for i in 0...(n - (1 << k)) {
        (current + i).initialize(to: O.op(previous[i], previous[i + half]))
      }
    }
  }

  deinit {
    storage.deinitialize(count: Self.storageCount(count: count, levels: levels))
    storage.deallocate()
  }

  /// 区間 [l, r) の積。l < r であること。
  @inlinable
  public func prod(_ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l < r && r <= count)
    // 2^k <= r - l < 2^(k+1) となる k。長さ 2^k の 2 区間が [l, r) を重なりながら覆う。
    let k = Int.bitWidth - 1 - (r - l).leadingZeroBitCount
    let row = level(k)
    return O.op(row[l], row[r - (1 << k)])
  }

  /// `prod(range.lowerBound, range.upperBound)` と同じ。
  @inlinable
  public subscript(range: Range<Int>) -> S {
    prod(range.lowerBound, range.upperBound)
  }
}
