@testable import AtCoderLectures
import AtCoder
import XCTest

final class PersistentSegTreeTests: XCTestCase {

  private enum Sum: SegTreeOperator {
    static let e = 0
    static func op(_ x: Int, _ y: Int) -> Int { x + y }
  }

  /// 一次関数の合成。可換でないので、区間の結合順を確かめられる。
  private enum Affine: SegTreeOperator {
    static let e = (a: 1, b: 0)
    static func op(_ f: (a: Int, b: Int), _ g: (a: Int, b: Int)) -> (a: Int, b: Int) {
      (g.a * f.a % 998_244_353, (g.a * f.b + g.b) % 998_244_353)
    }
  }

  func test_branchFromSameVersion() {
    // 同じ版から二つに分岐させ、親と両方の子を配列と照合する
    var tree = PersistentSegTree<Sum>([1, 2, 3, 4, 5])
    let base = tree.initial
    let left = tree.set(base, 1, 20)
    let right = tree.set(base, 3, 40)
    let expected: [(PersistentSegTree<Sum>.Version, [Int])] = [
      (base, [1, 2, 3, 4, 5]), (left, [1, 20, 3, 4, 5]), (right, [1, 2, 3, 40, 5]),
    ]
    for (version, a) in expected {
      for l in 0...5 {
        for r in l...5 {
          XCTAssertEqual(tree.prod(version, l, r), a[l..<r].reduce(0, +))
        }
      }
      for p in 0..<5 { XCTAssertEqual(tree.get(version, p), a[p]) }
    }
  }

  func test_randomHistoryAgainstArrays() {
    var rng = Xorshift(seed: 2)
    for n in [1, 2, 3, 8, 13] {
      let first = (0..<n).map { _ in (a: Int.random(in: 1..<10, using: &rng), b: Int.random(in: 0..<10, using: &rng)) }
      var tree = PersistentSegTree<Affine>(first)
      var versions = [tree.initial]
      var arrays = [first]
      for _ in 0..<200 {
        // 過去のどの版からでも更新できる
        let from = Int.random(in: 0..<versions.count, using: &rng)
        let p = Int.random(in: 0..<n, using: &rng)
        let x = (a: Int.random(in: 1..<10, using: &rng), b: Int.random(in: 0..<10, using: &rng))
        versions.append(tree.set(versions[from], p, x))
        var a = arrays[from]
        a[p] = x
        arrays.append(a)

        let check = Int.random(in: 0..<versions.count, using: &rng)
        let l = Int.random(in: 0...n, using: &rng)
        let r = Int.random(in: l...n, using: &rng)
        let expected = arrays[check][l..<r].reduce(Affine.e, Affine.op)
        let actual = tree.prod(versions[check], l, r)
        XCTAssertTrue(actual == expected, "n=\(n) v=\(check) [\(l), \(r))")
      }
      // 一点更新ごとに作るノードは根から葉までの経路の分だけ
      let height = n == 1 ? 1 : Int.bitWidth - (n - 1).leadingZeroBitCount + 1
      XCTAssertLessThanOrEqual(tree.nodeCount, (2 * n - 1) + 200 * height)
    }
  }

  func test_rangeKthSmallestByTwoVersions() {
    // range_kth_smallest の解き方: 値の出現数を数える木を、列の先頭から 1 個ずつ足した版で持つ。
    // 版 r と版 l の差が区間 [l, r) の値の出現数になる
    let a = [5, 1, 4, 1, 3, 9, 2, 6]
    let values = Array(Set(a)).sorted()
    var tree = PersistentSegTree<Sum>([Int](repeating: 0, count: values.count))
    var prefix = [tree.initial]
    for x in a {
      let p = values.firstIndex(of: x)!
      prefix.append(tree.set(prefix.last!, p, tree.get(prefix.last!, p) + 1))
    }
    for l in 0..<a.count {
      for r in (l + 1)...a.count {
        let sorted = a[l..<r].sorted()
        for k in 0..<sorted.count {
          // 出現数の累積が k を超える最初の値
          let p = values.indices.first { tree.prod(prefix[r], 0, $0 + 1) - tree.prod(prefix[l], 0, $0 + 1) > k }!
          XCTAssertEqual(values[p], sorted[k])
        }
      }
    }
  }

  func test_releasesAllElements() {
    // 参照を持つ要素で版を重ね、木が消えた後に残っていないか確かめる
    let tracker = Tracker()
    for n in [1, 2, 5, 8] {
      do {
        var tree = PersistentSegTree<FirstToken>((0..<n).map { Item(id: $0, token: Token(tracker)) })
        var version = tree.initial
        for i in 0..<100 {
          version = tree.set(version, i % n, Item(id: n + i, token: Token(tracker)))
        }
        XCTAssertGreaterThan(tree.nodeCount, 100)
        XCTAssertEqual(tree.prod(tree.initial, 0, n).id, 0)
      }
      XCTAssertEqual(tracker.alive, 0, "n=\(n)")
    }
  }

  func test_emptyInput() {
    let tree = PersistentSegTree<Sum>([])
    XCTAssertEqual(tree.prod(tree.initial, 0, 0), 0)
  }
}

private final class Tracker {
  var alive = 0
}

private final class Token {
  let tracker: Tracker

  init(_ tracker: Tracker) {
    self.tracker = tracker
    tracker.alive += 1
  }

  deinit { tracker.alive -= 1 }
}

private struct Item {
  var id: Int
  var token: Token?
}

/// 左から見て最初の、token を持つ要素。token の無い要素が単位元。
private enum FirstToken: SegTreeOperator {
  static var e: Item { Item(id: -1, token: nil) }
  static func op(_ x: Item, _ y: Item) -> Item { x.token == nil ? y : x }
}
