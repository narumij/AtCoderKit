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

/// x ↦ b x + c (mod 998244353)。非可換
private enum Affine: DualSegTreeOperator {
  static let mod = 998_244_353
  static func mapping(_ f: (Int, Int), _ x: Int) -> Int { (f.0 * x + f.1) % mod }
  static func composition(_ f: (Int, Int), _ g: (Int, Int)) -> (Int, Int) {
    (f.0 * g.0 % mod, (f.0 * g.1 + f.1) % mod)
  }
  static var id: (Int, Int) { (1, 0) }
}

/// 区間代入。nil は恒等。非可換
private enum Assign: DualSegTreeOperator {
  static func mapping(_ f: Int?, _ x: Int) -> Int { f ?? x }
  static func composition(_ f: Int?, _ g: Int?) -> Int? { f ?? g }
  static var id: Int? { nil }
}

/// 区間 chmax。可換
private enum ChMax: DualSegTreeOperator {
  static func mapping(_ f: Int, _ x: Int) -> Int { max(f, x) }
  static func composition(_ f: Int, _ g: Int) -> Int { max(f, g) }
  static var id: Int { .min }
}

final class DualSegTreeTests: XCTestCase {

  func test_affineRandomAgainstArray() {
    var rng = Xorshift(seed: 61)
    for n in [1, 2, 3, 5, 8, 13, 31, 32, 33, 100] {
      var naive = (0..<n).map { _ in Int.random(in: 0..<Affine.mod, using: &rng) }
      var tree = DualSegTree<Affine>(naive)
      for _ in 0..<500 {
        switch Int.random(in: 0..<10, using: &rng) {
        case 0:
          let p = Int.random(in: 0..<n, using: &rng)
          let x = Int.random(in: 0..<Affine.mod, using: &rng)
          tree[p] = x
          naive[p] = x
        case 1:
          XCTAssertEqual(tree.all(), naive)
        default:
          let l = Int.random(in: 0...n, using: &rng)
          let r = Int.random(in: l...n, using: &rng)
          let f = (Int.random(in: 0..<Affine.mod, using: &rng), Int.random(in: 0..<Affine.mod, using: &rng))
          tree.apply(l, r, f)
          for i in l..<r { naive[i] = Affine.mapping(f, naive[i]) }
        }
        let p = Int.random(in: 0..<n, using: &rng)
        XCTAssertEqual(tree.get(p), naive[p], "n=\(n) p=\(p)")
      }
      XCTAssertEqual((0..<n).map { tree[$0] }, naive)
    }
  }

  func test_assignRandomAgainstArray() {
    var rng = Xorshift(seed: 62)
    let n = 50
    var naive = [Int](repeating: 0, count: n)
    var tree = DualSegTree<Assign>(count: n, initial: 0)
    for step in 0..<2000 {
      let l = Int.random(in: 0..<n, using: &rng)
      let r = Int.random(in: (l + 1)...n, using: &rng)
      tree.apply(l, r, step)
      for i in l..<r { naive[i] = step }
      if step % 50 == 0 {
        XCTAssertEqual((0..<n).map { tree.get($0) }, naive)
      }
    }
    XCTAssertEqual(tree.all(), naive)
  }

  func test_chmaxRandomAgainstArray() {
    var rng = Xorshift(seed: 63)
    let n = 37
    var naive = (0..<n).map { _ in Int.random(in: -100...100, using: &rng) }
    var tree = DualSegTree<ChMax>(naive)
    for _ in 0..<1000 {
      let l = Int.random(in: 0...n, using: &rng)
      let r = Int.random(in: l...n, using: &rng)
      let f = Int.random(in: -100...150, using: &rng)
      tree.apply(l, r, f)
      for i in l..<r { naive[i] = max(naive[i], f) }
      let p = Int.random(in: 0..<n, using: &rng)
      XCTAssertEqual(tree[p], naive[p])
    }
    XCTAssertEqual(tree.all(), naive)
  }

  func test_pointApplyAndEmptyRange() {
    var tree = DualSegTree<Assign>([1, 2, 3, 4, 5])
    tree.apply(2, 9)
    tree.apply(3, 3, 7)
    tree.apply(0, 0, 7)
    XCTAssertEqual(tree.all(), [1, 2, 9, 4, 5])
  }

  func test_emptyInput() {
    var tree = DualSegTree<ChMax>([])
    XCTAssertEqual(tree.count, 0)
    tree.apply(0, 0, 5)
    XCTAssertEqual(tree.all(), [])
  }
}
