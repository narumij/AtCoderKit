@testable import AtCoderLectures
import XCTest

final class SqrtTreeTests: XCTestCase {

  private enum Concat: RangeQueryOperator {
    static func op(_ x: String, _ y: String) -> String { x + y }
  }

  private enum Sum: RangeQueryOperator {
    static func op(_ x: Int, _ y: Int) -> Int { x + y }
  }

  /// 一次関数の合成。可換でもべき等でもない。op(f, g) は「f の後に g」
  private enum Affine: RangeQueryOperator {
    static let mod = 998_244_353
    static func op(_ f: (a: Int, b: Int), _ g: (a: Int, b: Int)) -> (a: Int, b: Int) {
      (g.a * f.a % mod, (g.a * f.b + g.b) % mod)
    }
  }

  func test_concatenationKeepsOrderForAllRanges() {
    // 段が 0 個（N <= 2）、1 個（K = 2, 3）、2 個（K = 4 ... 7）の境目を含む長さ
    let letters = (0..<70).map { String(UnicodeScalar(UInt8(97 + $0 % 26))) }
    for n in [1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 31, 33, 64, 65, 70] {
      let a = Array(letters.prefix(n))
      let tree = SqrtTree<Concat>(a)
      XCTAssertEqual(tree.count, n)
      for l in 0..<n {
        for r in (l + 1)...n {
          XCTAssertEqual(tree.prod(l, r), a[l..<r].joined(), "n=\(n) [\(l), \(r))")
        }
      }
    }
  }

  func test_affineAllRangesUpToThreeLevels() {
    // K = 8 で段が 3 個（ノードの長さ 2^8, 2^4, 2^2）。N = 2^8 の前後をすべての区間で照合する
    var rng = Xorshift(seed: 11)
    for n in [255, 256, 257, 300] {
      let a = (0..<n).map { _ in (a: Int.random(in: 1..<Affine.mod, using: &rng), b: Int.random(in: 0..<Affine.mod, using: &rng)) }
      let tree = SqrtTree<Affine>(a)
      for l in 0..<n {
        var expected = a[l]
        for r in (l + 1)...n {
          if r > l + 1 { expected = Affine.op(expected, a[r - 1]) }
          let actual = tree.prod(l, r)
          XCTAssertTrue(actual == expected, "n=\(n) [\(l), \(r))")
        }
      }
    }
  }

  func test_affineRandomRangesOnLargeInput() {
    // K = 17 で段が 4 個（2^17, 2^8, 2^4, 2^2）
    var rng = Xorshift(seed: 12)
    let n = 100_000
    let a = (0..<n).map { _ in (a: Int.random(in: 1..<Affine.mod, using: &rng), b: Int.random(in: 0..<Affine.mod, using: &rng)) }
    let tree = SqrtTree<Affine>(a)
    for _ in 0..<300 {
      let l = Int.random(in: 0..<n, using: &rng)
      let r = Int.random(in: (l + 1)...n, using: &rng)
      let expected = a[(l + 1)..<r].reduce(a[l], Affine.op)
      let actual = tree.prod(l, r)
      XCTAssertTrue(actual == expected, "[\(l), \(r))")
    }
  }

  func test_sumAndSubscript() {
    let a = [3, -1, 4, 1, -5, 9, 2, -6]
    let tree = SqrtTree<Sum>(a)
    XCTAssertEqual(tree[0..<8], 7)
    XCTAssertEqual(tree[2..<6], 9)
    XCTAssertEqual(tree[5..<6], 9)
  }

  func test_emptyInput() {
    let tree = SqrtTree<Sum>([])
    XCTAssertEqual(tree.count, 0)
  }

  func test_releasesAllElements() {
    // 参照型の要素で、木が消えた後に残っていないか確かめる
    let tracker = SqrtTracker()
    for n in [0, 1, 2, 3, 5, 8, 17, 100, 257] {
      do {
        let a = (0..<n).map { SqrtTag($0, tracker) }
        let tree = SqrtTree<SqrtKeepLeft>(a)
        if n > 0 { XCTAssertEqual(tree.prod(0, n).id, 0) }
      }
      XCTAssertEqual(tracker.alive, 0, "n=\(n)")
    }
  }
}

private final class SqrtTracker {
  var alive = 0
}

private final class SqrtTag {
  let id: Int
  let tracker: SqrtTracker

  init(_ id: Int, _ tracker: SqrtTracker) {
    self.id = id
    self.tracker = tracker
    tracker.alive += 1
  }

  deinit { tracker.alive -= 1 }
}

private enum SqrtKeepLeft: RangeQueryOperator {
  static func op(_ x: SqrtTag, _ y: SqrtTag) -> SqrtTag { x }
}
