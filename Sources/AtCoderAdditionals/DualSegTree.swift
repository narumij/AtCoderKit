// (claude) 双対セグメント木
//
// (claude) 遅延セグ木から値のモノイド（op, e）を除き、作用素だけを持たせたもの。
// (claude) できるのは区間への作用と 1 点の取得で、区間積は取れない。
//
// (claude) - 各ノードは作用素を 1 つ持つ。葉は元の値も持つ。
// (claude) - apply(l, r, f): 区間を覆うノードの作用素に f を合成する。合成が非可換でも正しくなるよう、
// (claude)   先に l と r の境界の祖先から作用素を子へ押し下げる（ACL lazy_segtree の push と同じ）。
// (claude)   可換な作用素でもこのまま使える。押し下げの分だけ定数倍が増えるが計算量は変わらない。
// (claude) - get(p): 押し下げにより、あるノードに作用素が載った時点でその祖先はすべて恒等になっている。
// (claude)   よって祖先に残る作用素ほど新しく、葉から根へ composition(祖先, ここまで) と合成すればよい。
// (claude)   木を書き換えないので get は非 mutating。
//
// (claude) composition(f, g) は「g の後に f」を表す（ACL と同じ約束）。

public protocol DualSegTreeOperator {
  associatedtype S
  associatedtype F

  static func mapping(_ f: F, _ x: S) -> S
  static func composition(_ f: F, _ g: F) -> F
  static var id: F { get }
}

public struct DualSegTree<O: DualSegTreeOperator> {
  public typealias S = O.S
  public typealias F = O.F

  @usableFromInline let n: Int
  @usableFromInline let size: Int
  @usableFromInline let log: Int
  @usableFromInline var values: [S]
  @usableFromInline var lazy: [F]

  public init(_ values: [S]) {
    n = values.count
    var log = 0
    while (1 << log) < n { log += 1 }
    self.log = log
    size = 1 << log
    self.values = values
    lazy = [F](repeating: O.id, count: 2 * size)
  }

  public init(count: Int, initial: S) {
    self.init([S](repeating: initial, count: count))
  }

  public var count: Int { n }

  /// [l, r) の各要素に f を作用させる。
  @inlinable
  public mutating func apply(_ l: Int, _ r: Int, _ f: F) {
    precondition(0 <= l && l <= r && r <= n)
    if l == r { return }
    var l = l + size
    var r = r + size
    // (claude) 境界で切れるノードの祖先を上から押し下げ、これから載せるノードの祖先を恒等にする
    for i in stride(from: log, through: 1, by: -1) {
      if (l >> i) << i != l { push(l >> i) }
      if (r >> i) << i != r { push((r - 1) >> i) }
    }
    while l < r {
      if l & 1 == 1 {
        compose(l, f)
        l += 1
      }
      if r & 1 == 1 {
        r -= 1
        compose(r, f)
      }
      l >>= 1
      r >>= 1
    }
  }

  /// p 番目の要素に f を作用させる。
  @inlinable
  public mutating func apply(_ p: Int, _ f: F) {
    apply(p, p + 1, f)
  }

  /// p 番目の要素。
  @inlinable
  public func get(_ p: Int) -> S {
    precondition(0 <= p && p < n)
    var k = p + size
    var f = lazy[k]
    k >>= 1
    while k > 0 {
      f = O.composition(lazy[k], f)
      k >>= 1
    }
    return O.mapping(f, values[p])
  }

  /// p 番目の要素を x に置き換える。
  @inlinable
  public mutating func set(_ p: Int, _ x: S) {
    precondition(0 <= p && p < n)
    let k = p + size
    for i in stride(from: log, through: 1, by: -1) { push(k >> i) }
    lazy[k] = O.id
    values[p] = x
  }

  @inlinable
  public subscript(p: Int) -> S {
    get { get(p) }
    set { set(p, newValue) }
  }

  /// すべての要素。作用素をすべて葉まで押し下げるので O(N)。
  @inlinable
  public mutating func all() -> [S] {
    for k in 1..<size { push(k) }
    return (0..<n).map { O.mapping(lazy[size + $0], values[$0]) }
  }

  @inlinable
  mutating func compose(_ k: Int, _ f: F) {
    lazy[k] = O.composition(f, lazy[k])
  }

  @inlinable
  mutating func push(_ k: Int) {
    compose(2 * k, lazy[k])
    compose(2 * k + 1, lazy[k])
    lazy[k] = O.id
  }
}
