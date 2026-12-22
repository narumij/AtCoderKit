// (claude) 講座: Sqrt Tree https://info.atcoder.jp/entry/algorithm_lectures/sqrt_tree
//
// (claude) 講座との対応
// (claude) - 演算はモノイドの積 *。ただし単位元は使わない（空の区間は問わない）。べき等や可換である必要はない。
// (claude) - §4.1 平方分割: ノードの区間を子ブロックに分け、次の 3 つを持つ。
// (claude)     Prefix[i]  = i を含むブロックの先頭から i までの積
// (claude)     Suffix[i]  = i からそのブロックの末尾までの積
// (claude)     Between(a, b) = ブロック a の先頭からブロック b の末尾までの積（同じノード内の a <= b）
// (claude)   L と R - 1 が別のブロックなら Suffix[L] * Between(L のブロック + 1, R - 1 のブロック - 1) * Prefix[R - 1]。
// (claude)   間のブロックが無ければ Between は省く。
// (claude) - §4.2 木: ノードを平方分割したブロックを子ノードとして、長さ 2 以下になるまで繰り返す。
// (claude)   高さは O(log log N)。Prefix と Suffix は段ごとに長さ N の列 1 本ずつにまとまる。
// (claude) - §4.3 高速化: 段 lv のノードの長さを 2^K1、ブロックの長さを 2^K2（K2 = ⌊K1 / 2⌋）とする。
// (claude)   2^K >= N の K から始め、K1 = K, ⌊K/2⌋, ⌊K/4⌋, ... と K1 > 1 の間だけ段を作る。
// (claude)   L と R - 1 が段 lv の同じノードにあり別のブロックにあるのは、L ⊕ (R - 1) の最上位ビットが
// (claude)   K2 以上 K1 未満のとき。これを表 levelOfBit にしておき、クエリで木を降りずに段を決める。
// (claude)   最上位ビットが 0（R - 1 = L + 1 で同じ長さ 2 のブロック）なら A_L * A_{L+1} を直接計算する。
// (claude) - §4.3 の具体的な段の取り方と Between の並べ方は、講座 §4.4 の実装例
// (claude)   （https://judge.yosupo.jp/submission/335223）に合わせた。
//
// (claude) Between の並べ方（段ごと）
// (claude) - 1 ノードの子ブロックは m = 2^(K1 - K2) 個。ノード内の番号 b のブロックについて、
// (claude)   Between(b, b), Between(b - 1, b), ..., Between(0, b) を続けて並べる（b + 1 個）。
// (claude)   ノード k の先頭は k · m(m + 1)/2、その中の b の行の先頭は b(b + 1)/2、Between(a, b) は行の b - a 番目。
// (claude) - Between に入るのは区間の両側にブロックが残る場合だけなので、末尾の欠けたブロックは入れない。
//
// (claude) メモリ
// (claude) - A と、各段の Prefix、Suffix、Between をすべて 1 回の確保に並べる。全部の場所を埋めるので、
// (claude)   解放は deinitialize と deallocate の 1 回ずつで済む。段の情報（K1 と先頭位置）と levelOfBit は整数の表。

/// 更新のない列 A の区間積を、前計算 O(N log log N)、クエリ O(1)（演算 2 回）で求める。
///
/// 区間は半開区間 [L, R)。
public struct SqrtTree<O: RangeQueryOperator>: ~Copyable {
  public typealias S = O.S

  /// 元の列の長さ N。
  public let count: Int
  /// 段の数。
  @usableFromInline let levels: Int
  /// storage の要素数。
  @usableFromInline let storageCount: Int
  // (claude) 先頭 N 個が A。続いて段ごとに Prefix（N 個）、Suffix（N 個）、Between
  @usableFromInline let storage: UnsafeMutablePointer<S>
  // (claude) levelLog[lv] は段 lv のノードの長さの log₂（講座 §4.3 の説明で K1）
  @usableFromInline let levelLog: UnsafeMutablePointer<Int>
  // (claude) levelBase[lv] は段 lv の Prefix の storage 内の先頭位置
  @usableFromInline let levelBase: UnsafeMutablePointer<Int>
  // (claude) levelOfBit[t] は L ⊕ (R - 1) の最上位ビットが t のときに答える段。-1 なら直接計算する
  @usableFromInline let levelOfBit: UnsafeMutablePointer<Int>

  @inlinable func prefix(_ lv: Int) -> UnsafeMutablePointer<S> { storage + levelBase[lv] }
  @inlinable func suffix(_ lv: Int) -> UnsafeMutablePointer<S> { storage + levelBase[lv] + count }
  @inlinable func between(_ lv: Int) -> UnsafeMutablePointer<S> { storage + levelBase[lv] + 2 * count }

  /// 段の Between の要素数。n 個の完全なブロックを m 個ずつノードにまとめる。
  @inlinable
  static func betweenCount(blocks n: Int, perNode m: Int) -> Int {
    let r = n % m
    return n / m * (m * (m + 1) / 2) + r * (r + 1) / 2
  }

  @inlinable
  public init(_ a: [S]) {
    let n = a.count
    count = n
    // (claude) 2^K >= N の最小の K
    let k = n <= 1 ? 0 : Int.bitWidth - (n - 1).leadingZeroBitCount

    // (claude) §4.3 段 lv のノードの長さ 2^K1。K1 = K, ⌊K/2⌋, ... と K1 > 1 の間だけ作る
    var logs: [Int] = []
    var bitToLevel = [Int](repeating: -1, count: k)
    var k1 = k
    while k1 > 1 {
      // (claude) 最上位ビットが K2 以上 K1 未満なら、この段のノード内で別のブロックに分かれる
      for t in (k1 / 2)..<k1 { bitToLevel[t] = logs.count }
      logs.append(k1)
      k1 /= 2
    }
    levels = logs.count
    levelLog = .allocate(capacity: levels)
    levelLog.initialize(from: logs, count: levels)
    levelOfBit = .allocate(capacity: k)
    levelOfBit.initialize(from: bitToLevel, count: k)

    // (claude) 各段の先頭位置を決めてから、全体を 1 回で確保する
    levelBase = .allocate(capacity: levels)
    var total = n
    for lv in 0..<levels {
      (levelBase + lv).initialize(to: total)
      let (k1, k2) = (logs[lv], logs[lv] / 2)
      total += 2 * n + Self.betweenCount(blocks: n >> k2, perNode: 1 << (k1 - k2))
    }
    storageCount = total
    storage = .allocate(capacity: total)
    _ = UnsafeMutableBufferPointer(start: storage, count: n).initialize(from: a)

    for lv in 0..<levels {
      let (k1, k2) = (logs[lv], logs[lv] / 2)
      let mask = (1 << k2) - 1
      let (p, s, b) = (prefix(lv), suffix(lv), between(lv))
      // (claude) §4.1 Prefix: ブロックの先頭から右へ順に掛ける
      for i in 0..<n {
        (p + i).initialize(to: i & mask == 0 ? a[i] : O.op(p[i - 1], a[i]))
      }
      // (claude) §4.1 Suffix: ブロックの末尾（N で切れる）から左へ順に掛ける
      for i in stride(from: n - 1, through: 0, by: -1) {
        (s + i).initialize(to: i + 1 == n || (i + 1) & mask == 0 ? a[i] : O.op(a[i], s[i + 1]))
      }
      // (claude) §4.1 Between: ノード内のブロック j ごとに Between(j, j), Between(j - 1, j), ... を並べる
      let perNode = k1 - k2
      var w = 0
      for j in 0..<(n >> k2) {
        // (claude) ブロック j の積はブロック先頭の Suffix
        (b + w).initialize(to: s[j << k2])
        w += 1
        // (claude) ブロック j と同じノードの最初のブロック
        let first = (j >> perNode) << perNode
        for i in stride(from: j - 1, through: first, by: -1) {
          (b + w).initialize(to: O.op(s[i << k2], b[w - 1]))
          w += 1
        }
      }
    }
  }

  deinit {
    storage.deinitialize(count: storageCount)
    storage.deallocate()
    levelLog.deallocate()
    levelBase.deallocate()
    levelOfBit.deallocate()
  }

  /// 区間 [L, R) の積。L < R であること。
  @inlinable
  public func prod(_ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l < r && r <= count)
    let r = r - 1  // (claude) 以下 R - 1 を r と書く
    if l == r { return storage[l] }
    // (claude) §4.3 L ⊕ (R - 1) の最上位ビットから段を決める
    let lv = levelOfBit[Int.bitWidth - 1 - (l ^ r).leadingZeroBitCount]
    if lv < 0 { return O.op(storage[l], storage[r]) }
    let (k1, k2) = (levelLog[lv], levelLog[lv] / 2)
    // (claude) §4.1 Suffix[L] * Between * Prefix[R - 1]
    var result = suffix(lv)[l]
    let (a, b) = ((l >> k2) + 1, (r >> k2) - 1)
    if a <= b {
      // (claude) a と b は同じノードの中。ノード内の番号にして Between(a, b) を読む
      let perNode = k1 - k2
      let m = 1 << perNode
      let node = a >> perNode
      let (a, b) = (a & (m - 1), b & (m - 1))
      let index = node * (m * (m + 1) / 2) + b * (b + 1) / 2 + (b - a)
      result = O.op(result, between(lv)[index])
    }
    return O.op(result, prefix(lv)[r])
  }

  /// `prod(range.lowerBound, range.upperBound)` と同じ。
  @inlinable
  public subscript(range: Range<Int>) -> S {
    prod(range.lowerBound, range.upperBound)
  }
}
