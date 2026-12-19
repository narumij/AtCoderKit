@testable import AtCoderAdditionals
import XCTest

/// 再現できる乱数
private struct Xorshift: RandomNumberGenerator {
  var state: UInt64
  init(seed: UInt64) { state = seed }
  mutating func next() -> UInt64 {
    state ^= state << 13
    state ^= state >> 7
    state ^= state << 17
    return state
  }
}

/// 区間 chmin・chmax・加算と区間和（Ji Driver Segment Tree）。
///
/// 作用 f(x) = min(max(x + add, lower), upper)。ノードは最大値・2 番目の最大値・最大値の個数と、
/// 最小値側の同じものを持つ。chmin(a) は 2 番目の最大値 < a のとき最大値だけを書き換えれば済み、
/// そうでなければ失敗して子に潜る。chmax も同様。
private enum ChminChmaxAddSum: SegTreeBeatsOperator {
  struct S: Equatable {
    var length = 0
    var sum = 0
    var max = Int.min, max2 = Int.min, maxCount = 0
    var min = Int.max, min2 = Int.max, minCount = 0

    init() {}
    init(_ v: Int) {
      length = 1
      sum = v
      (max, maxCount) = (v, 1)
      (min, minCount) = (v, 1)
    }
  }

  struct F {
    var add = 0
    var lower = Int.min
    var upper = Int.max
    static func chmin(_ a: Int) -> F { F(upper: a) }
    static func chmax(_ a: Int) -> F { F(lower: a) }
    static func add(_ a: Int) -> F { F(add: a) }
  }

  /// ±∞ を表す Int.min / Int.max は動かさない
  static func shift(_ v: Int, _ a: Int) -> Int { v == .min || v == .max ? v : v + a }

  static var e: S { S() }
  static var id: F { F() }

  static func op(_ a: S, _ b: S) -> S {
    if a.length == 0 { return b }
    if b.length == 0 { return a }
    var c = S()
    c.length = a.length + b.length
    c.sum = a.sum + b.sum
    if a.max > b.max {
      (c.max, c.maxCount, c.max2) = (a.max, a.maxCount, Swift.max(a.max2, b.max))
    } else if a.max < b.max {
      (c.max, c.maxCount, c.max2) = (b.max, b.maxCount, Swift.max(a.max, b.max2))
    } else {
      (c.max, c.maxCount, c.max2) = (a.max, a.maxCount + b.maxCount, Swift.max(a.max2, b.max2))
    }
    if a.min < b.min {
      (c.min, c.minCount, c.min2) = (a.min, a.minCount, Swift.min(a.min2, b.min))
    } else if a.min > b.min {
      (c.min, c.minCount, c.min2) = (b.min, b.minCount, Swift.min(a.min, b.min2))
    } else {
      (c.min, c.minCount, c.min2) = (a.min, a.minCount + b.minCount, Swift.min(a.min2, b.min2))
    }
    return c
  }

  static func composition(_ f: F, _ g: F) -> F {
    // f(g(x)) = clamp(clamp(x + g.add + f.add, g.lower + f.add, g.upper + f.add), f.lower, f.upper)
    let lower = shift(g.lower, f.add)
    let upper = shift(g.upper, f.add)
    return F(
      add: g.add + f.add,
      lower: Swift.min(Swift.max(lower, f.lower), f.upper),
      upper: Swift.min(Swift.max(upper, f.lower), f.upper))
  }

  static func mapping(_ f: F, _ x: S) -> S? {
    if x.length == 0 { return x }
    // 値が 1 種類なら、そのまま計算できる
    if x.max == x.min {
      let v = Swift.min(Swift.max(x.max + f.add, f.lower), f.upper)
      var y = S(v)
      y.length = x.length
      y.sum = v * x.length
      (y.maxCount, y.minCount) = (x.length, x.length)
      return y
    }
    var y = x
    // 加算
    y.sum += f.add * y.length
    y.max += f.add
    y.min += f.add
    y.max2 = shift(y.max2, f.add)
    y.min2 = shift(y.min2, f.add)
    // chmax(lower): 最小値だけが動く範囲なら書き換える
    if f.lower > y.min {
      guard f.lower < y.min2 else { return nil }
      y.sum += (f.lower - y.min) * y.minCount
      if y.max2 == y.min { y.max2 = f.lower }
      y.min = f.lower
    }
    // chmin(upper): 最大値だけが動く範囲なら書き換える
    if f.upper < y.max {
      guard f.upper > y.max2 else { return nil }
      y.sum -= (y.max - f.upper) * y.maxCount
      if y.min2 == y.max { y.min2 = f.upper }
      y.max = f.upper
    }
    return y
  }
}

/// ABC430 の解説の Segment Tree Beats。各位置に集合を持ち、区間に要素を追加・削除し、
/// 区間内の集合の要素数の最大値とその個数を求める。集合は UInt64 のビット列。
///
/// 作用 f(x) = (x ∩ keep) ∪ put。ノードは和集合 union、積集合 intersection、最大値と個数を持つ。
/// 作用に関わる要素が「区間内のすべての集合に入っている、またはどれにも入っていない」なら
/// どの集合の要素数も同じだけ動くので計算でき、そうでなければ失敗する。
/// 失敗のたびに union \ intersection が真に小さくなる。
private enum SetCount: SegTreeBeatsOperator {
  struct S: Equatable {
    var intersection: UInt64 = ~0
    var union: UInt64 = 0
    var max = 0
    var count = 0

    static func leaf(_ set: UInt64) -> S {
      S(intersection: set, union: set, max: set.nonzeroBitCount, count: 1)
    }
  }

  struct F {
    var keep: UInt64 = ~0
    var put: UInt64 = 0
    static func insert(_ x: Int) -> F { F(put: 1 << x) }
    static func remove(_ x: Int) -> F { F(keep: ~(1 << x)) }
  }

  static var e: S { S() }
  static var id: F { F() }

  static func op(_ a: S, _ b: S) -> S {
    var c = S(intersection: a.intersection & b.intersection, union: a.union | b.union)
    if a.max > b.max {
      (c.max, c.count) = (a.max, a.count)
    } else if a.max < b.max {
      (c.max, c.count) = (b.max, b.count)
    } else {
      (c.max, c.count) = (a.max, a.count + b.count)
    }
    return c
  }

  static func composition(_ f: F, _ g: F) -> F {
    F(keep: g.keep & f.keep, put: (g.put & f.keep) | f.put)
  }

  static func mapping(_ f: F, _ x: S) -> S? {
    if x.count == 0 { return x }  // e
    if (x.union ^ x.intersection) & (~f.keep | f.put) != 0 { return nil }
    var y = x
    y.max -= (y.intersection & ~f.keep).nonzeroBitCount
    y.intersection &= f.keep
    y.union &= f.keep
    y.max += (~y.union & f.put).nonzeroBitCount
    y.intersection |= f.put
    y.union |= f.put
    return y
  }
}

final class SegTreeBeatsTests: XCTestCase {

  fileprivate typealias JD = ChminChmaxAddSum

  func test_chminChmaxAddSumAgainstArray() {
    var rng = Xorshift(seed: 71)
    for n in [1, 2, 3, 7, 8, 9, 30] {
      var naive = (0..<n).map { _ in Int.random(in: -50...50, using: &rng) }
      var tree = SegTreeBeats<JD>(naive.map(JD.S.init))
      for _ in 0..<2000 {
        let l = Int.random(in: 0...n, using: &rng)
        let r = Int.random(in: l...n, using: &rng)
        let a = Int.random(in: -60...60, using: &rng)
        switch Int.random(in: 0..<5, using: &rng) {
        case 0:
          tree.apply(l, r, .chmin(a))
          for i in l..<r { naive[i] = min(naive[i], a) }
        case 1:
          tree.apply(l, r, .chmax(a))
          for i in l..<r { naive[i] = max(naive[i], a) }
        case 2:
          tree.apply(l, r, .add(a / 4))
          for i in l..<r { naive[i] += a / 4 }
        case 3:
          let p = Int.random(in: 0..<n, using: &rng)
          tree.set(p, JD.S(a))
          naive[p] = a
        default:
          let s = tree.prod(l, r)
          XCTAssertEqual(s.sum, naive[l..<r].reduce(0, +), "n=\(n) [\(l), \(r))")
          if l < r {
            XCTAssertEqual(s.max, naive[l..<r].max())
            XCTAssertEqual(s.min, naive[l..<r].min())
            XCTAssertEqual(s.maxCount, naive[l..<r].filter { $0 == s.max }.count)
            XCTAssertEqual(s.minCount, naive[l..<r].filter { $0 == s.min }.count)
          }
        }
      }
      XCTAssertEqual((0..<n).map { tree.get($0).sum }, naive)
      XCTAssertEqual(tree.allProd.sum, naive.reduce(0, +))
    }
  }

  func test_setCountAgainstArray() {
    var rng = Xorshift(seed: 72)
    for n in [1, 5, 16, 23] {
      var naive = (0..<n).map { _ in UInt64.random(in: 0..<256, using: &rng) }
      var tree = SegTreeBeats<SetCount>(naive.map(SetCount.S.leaf))
      for _ in 0..<2000 {
        let l = Int.random(in: 0...n, using: &rng)
        let r = Int.random(in: l...n, using: &rng)
        let x = Int.random(in: 0..<8, using: &rng)
        switch Int.random(in: 0..<3, using: &rng) {
        case 0:
          tree.apply(l, r, .insert(x))
          for i in l..<r { naive[i] |= 1 << x }
        case 1:
          tree.apply(l, r, .remove(x))
          for i in l..<r { naive[i] &= ~(1 << x) }
        default:
          guard l < r else { continue }
          let sizes = naive[l..<r].map(\.nonzeroBitCount)
          let s = tree.prod(l, r)
          XCTAssertEqual(s.max, sizes.max(), "n=\(n) [\(l), \(r))")
          XCTAssertEqual(s.count, sizes.filter { $0 == s.max }.count)
        }
      }
    }
  }

  func test_largeChminChmaxAdd() {
    // 大きめの入力で、区間和・最大値・最小値を配列と照合する。失敗の回数が抑えられていなければ終わらない
    var rng = Xorshift(seed: 73)
    let n = 1 << 13
    var naive = (0..<n).map { _ in Int.random(in: 0..<1_000_000_000, using: &rng) }
    var tree = SegTreeBeats<JD>(naive.map(JD.S.init))
    for step in 0..<30_000 {
      let l = Int.random(in: 0..<n, using: &rng)
      let r = Int.random(in: (l + 1)...n, using: &rng)
      let a = Int.random(in: 0..<1_000_000_000, using: &rng)
      switch step % 4 {
      case 0:
        tree.apply(l, r, .chmin(a))
        for i in l..<r { naive[i] = min(naive[i], a) }
      case 1:
        tree.apply(l, r, .chmax(a))
        for i in l..<r { naive[i] = max(naive[i], a) }
      case 2:
        tree.apply(l, r, .add(a % 1000 - 500))
        for i in l..<r { naive[i] += a % 1000 - 500 }
      default:
        let s = tree.prod(l, r)
        XCTAssertEqual(s.sum, naive[l..<r].reduce(0, +))
        XCTAssertEqual(s.max, naive[l..<r].max())
        XCTAssertEqual(s.min, naive[l..<r].min())
      }
    }
  }

  func test_emptyInput() {
    var tree = SegTreeBeats<JD>([])
    XCTAssertEqual(tree.count, 0)
    tree.apply(0, 0, .chmin(3))
    XCTAssertEqual(tree.prod(0, 0).sum, 0)
    XCTAssertEqual(tree.allProd.length, 0)
  }
}
