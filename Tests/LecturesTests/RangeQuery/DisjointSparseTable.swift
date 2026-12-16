/// Disjoint Sparse Table が使う演算。
///
/// `op` は結合的であること。べき等や可換である必要はなく、単位元も使わない。
public protocol DisjointSparseTableOperator {
  associatedtype S
  static func op(_ x: S, _ y: S) -> S
}

/// 更新のない列の区間積を、前計算 O(N log N)、問い合わせ O(1) で求める。
///
/// 区間は半開区間 [l, r)。区間どうしを重ねずに結合するので、和や文字列の連結にも使える。
public struct DisjointSparseTable<O: DisjointSparseTableOperator>: ~Copyable {
  public typealias S = O.S

  // 行 0 は元の列。行 k + 1 は段 k で、長さ 2^(k+1) の塊ごとに中央 m で左右に分け、
  //   左半分の i には [i, m) の積、右半分の i には [m, i] の積
  // を持つ。どの行も長さ n で全部埋まるので、領域は (段数 + 1) × n 個がすべて初期化済み。
  // 解放は deinitialize と deallocate の 1 回ずつで済む。

  /// 元の列の長さ。
  public let count: Int
  @usableFromInline let rows: Int
  @usableFromInline let storage: UnsafeMutablePointer<S>

  public init(_ elements: [S]) {
    let n = elements.count
    count = n
    // l と r - 1 の最上位の異なるビットが段を決める。n - 1 のビット幅だけ段が要る。
    let levels = n <= 1 ? 0 : Int.bitWidth - (n - 1).leadingZeroBitCount
    rows = levels + 1
    storage = .allocate(capacity: rows * n)
    _ = UnsafeMutableBufferPointer(start: storage, count: n).initialize(from: elements)
    for k in 0..<levels {
      let row = storage + (k + 1) * n
      let half = 1 << k
      for start in stride(from: 0, to: n, by: half * 2) {
        let mid = min(start + half, n)
        let end = min(start + half * 2, n)
        // 左半分: 中央から左へ伸ばす
        (row + mid - 1).initialize(to: elements[mid - 1])
        for i in stride(from: mid - 2, through: start, by: -1) {
          (row + i).initialize(to: O.op(elements[i], row[i + 1]))
        }
        // 右半分: 中央から右へ伸ばす
        if mid < end {
          (row + mid).initialize(to: elements[mid])
          for i in (mid + 1)..<end {
            (row + i).initialize(to: O.op(row[i - 1], elements[i]))
          }
        }
      }
    }
  }

  deinit {
    storage.deinitialize(count: rows * count)
    storage.deallocate()
  }

  /// 区間 [l, r) の積。l < r であること。
  @inlinable
  public func prod(_ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l < r && r <= count)
    if r - l == 1 { return storage[l] }
    // l と r - 1 は段 k の同じ塊の左右に分かれる
    let k = Int.bitWidth - 1 - (l ^ (r - 1)).leadingZeroBitCount
    let row = storage + (k + 1) * count
    return O.op(row[l], row[r - 1])
  }

  /// `prod(range.lowerBound, range.upperBound)` と同じ。
  @inlinable
  public subscript(range: Range<Int>) -> S {
    prod(range.lowerBound, range.upperBound)
  }
}
