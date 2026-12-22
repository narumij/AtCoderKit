// (claude) Segment Tree Beats
//
// (claude) hitonanode「atcoder::lazy_segtree に1行書き足すだけの抽象化 Segment Tree Beats」に合わせ、
// (claude) ACL の lazy_segtree に「mapping の失敗」を足したもの。
//
// (claude) - mapping(f, x) が f と x だけから計算できないとき nil を返す（失敗）。
// (claude) - 失敗したノードでは f を作用素に合成して子へ押し下げ、子から op で値を作り直す。
// (claude)   元記事の all_apply に足す 1 行 `if (d[k].fail) push(k), update(k);` に当たる。
// (claude)   失敗フラグを S に持たせる代わりに Optional で返す。
// (claude) - 速さは失敗の回数で決まる。失敗のたびに減るポテンシャルを Operator 側で設計すること。
//
// (claude) Operator への要請:
// (claude) - 葉（1 要素）では mapping は失敗しないこと。失敗すると precondition で止まる。
// (claude) - mapping(f, e) は失敗せず e のままであること。長さを 2 の冪に揃えた余りの葉にも作用が届くため。
//
// (claude) composition(f, g) は「g の後に f」を表す（ACL と同じ約束）。
//
// TODO: ACL lazy_segtree の maxRight / minLeft を移す。

public protocol SegTreeBeatsOperator {
  associatedtype S
  associatedtype F

  static func op(_ a: S, _ b: S) -> S
  static var e: S { get }
  /// f を x に作用させた値。f と x だけから計算できなければ nil。
  static func mapping(_ f: F, _ x: S) -> S?
  static func composition(_ f: F, _ g: F) -> F
  static var id: F { get }
}

public struct SegTreeBeats<O: SegTreeBeatsOperator> {
  public typealias S = O.S
  public typealias F = O.F

  @usableFromInline let n: Int
  @usableFromInline let size: Int
  @usableFromInline let log: Int
  @usableFromInline var d: [S]
  @usableFromInline var lz: [F]

  public init(_ values: [S]) {
    n = values.count
    var log = 0
    while (1 << log) < n { log += 1 }
    self.log = log
    size = 1 << log
    d = [S](repeating: O.e, count: 2 * size)
    lz = [F](repeating: O.id, count: size)
    for i in 0..<n { d[size + i] = values[i] }
    for k in stride(from: size - 1, through: 1, by: -1) { update(k) }
  }

  public init(count: Int) {
    self.init([S](repeating: O.e, count: count))
  }

  public var count: Int { n }

  @inlinable
  public mutating func set(_ p: Int, _ x: S) {
    precondition(0 <= p && p < n)
    let k = p + size
    for i in stride(from: log, through: 1, by: -1) { push(k >> i) }
    d[k] = x
    for i in stride(from: 1, through: log, by: 1) { update(k >> i) }
  }

  @inlinable
  public mutating func get(_ p: Int) -> S {
    precondition(0 <= p && p < n)
    let k = p + size
    for i in stride(from: log, through: 1, by: -1) { push(k >> i) }
    return d[k]
  }

  /// [l, r) の総積。
  @inlinable
  public mutating func prod(_ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l <= r && r <= n)
    if l == r { return O.e }
    var l = l + size
    var r = r + size
    for i in stride(from: log, through: 1, by: -1) {
      if (l >> i) << i != l { push(l >> i) }
      if (r >> i) << i != r { push((r - 1) >> i) }
    }
    var sml = O.e
    var smr = O.e
    while l < r {
      if l & 1 == 1 {
        sml = O.op(sml, d[l])
        l += 1
      }
      if r & 1 == 1 {
        r -= 1
        smr = O.op(d[r], smr)
      }
      l >>= 1
      r >>= 1
    }
    return O.op(sml, smr)
  }

  @inlinable
  public var allProd: S { d[1] }

  /// p 番目の要素に f を作用させる。
  @inlinable
  public mutating func apply(_ p: Int, _ f: F) {
    apply(p, p + 1, f)
  }

  /// [l, r) の各要素に f を作用させる。
  @inlinable
  public mutating func apply(_ l: Int, _ r: Int, _ f: F) {
    precondition(0 <= l && l <= r && r <= n)
    if l == r { return }
    let l0 = l + size
    let r0 = r + size
    for i in stride(from: log, through: 1, by: -1) {
      if (l0 >> i) << i != l0 { push(l0 >> i) }
      if (r0 >> i) << i != r0 { push((r0 - 1) >> i) }
    }
    var l = l0
    var r = r0
    while l < r {
      if l & 1 == 1 {
        allApply(l, f)
        l += 1
      }
      if r & 1 == 1 {
        r -= 1
        allApply(r, f)
      }
      l >>= 1
      r >>= 1
    }
    for i in stride(from: 1, through: log, by: 1) {
      if (l0 >> i) << i != l0 { update(l0 >> i) }
      if (r0 >> i) << i != r0 { update((r0 - 1) >> i) }
    }
  }

  @inlinable
  mutating func update(_ k: Int) {
    d[k] = O.op(d[2 * k], d[2 * k + 1])
  }

  @inlinable
  mutating func allApply(_ k: Int, _ f: F) {
    if let x = O.mapping(f, d[k]) {
      d[k] = x
      if k < size { lz[k] = O.composition(f, lz[k]) }
    } else {
      // (claude) 失敗: f を子へ押し下げ、子から作り直す（子でも失敗すれば再帰的に潜る）
      precondition(k < size, "SegTreeBeats: mapping が葉で失敗した")
      lz[k] = O.composition(f, lz[k])
      push(k)
      update(k)
    }
  }

  @inlinable
  mutating func push(_ k: Int) {
    allApply(2 * k, lz[k])
    allApply(2 * k + 1, lz[k])
    lz[k] = O.id
  }
}
