@testable import AtCoderLectures
import AtCoder
import XCTest

final class PersistentLazySegTreeTests: XCTestCase {

  /// persistent_range_affine_range_sum と同じ演算。区間和と区間アフィン変換（mod 998244353）。
  private enum AffineSum: LazySegTreeOperator {
    static let mod = 998_244_353
    static let e = (sum: 0, size: 0)
    static func op(_ x: (sum: Int, size: Int), _ y: (sum: Int, size: Int)) -> (sum: Int, size: Int) {
      ((x.sum + y.sum) % mod, x.size + y.size)
    }
    static func mapping(_ f: (a: Int, b: Int), _ x: (sum: Int, size: Int)) -> (sum: Int, size: Int) {
      ((f.a * x.sum + f.b * x.size) % mod, x.size)
    }
    /// f ∘ g（g を先に作用させる）
    static func composition(_ f: (a: Int, b: Int), _ g: (a: Int, b: Int)) -> (a: Int, b: Int) {
      (f.a * g.a % mod, (f.a * g.b + f.b) % mod)
    }
    static let id = (a: 1, b: 0)
  }

  private typealias Tree = PersistentLazySegTree<AffineSum>

  private func sum(_ tree: borrowing Tree, _ v: Tree.Version, _ l: Int, _ r: Int) -> Int {
    tree.prod(v, l, r).sum
  }

  func test_copyLikeLectureFigure() {
    // 講座 §4.4 の図: 右の木に左の木の 1 番目から 3 番目の要素をコピーして中央の木を作る
    var tree = Tree((0..<8).map { (sum: $0, size: 1) })
    let base = tree.initial
    let left = tree.apply(base, 0, 8, (a: 1, b: 100))  // 100, 101, ..., 107
    let right = tree.apply(base, 0, 8, (a: 2, b: 0))  // 0, 2, ..., 14
    let middle = tree.copy(right, from: left, 1, 4)
    XCTAssertEqual((0..<8).map { tree.get(middle, $0).sum }, [0, 101, 102, 103, 8, 10, 12, 14])
    // 元の二つの版は変わらない
    XCTAssertEqual((0..<8).map { tree.get(left, $0).sum }, (100..<108).map { $0 })
    XCTAssertEqual((0..<8).map { tree.get(right, $0).sum }, (0..<8).map { 2 * $0 })
  }

  func test_copiedRangeCarriesPendingUpdates() {
    // コピー元に未伝播の作用が残っていても、コピー先では反映済みの値になる
    var tree = Tree([(sum: 1, size: 1), (sum: 2, size: 1), (sum: 3, size: 1), (sum: 4, size: 1)])
    let source = tree.apply(tree.initial, 0, 4, (a: 10, b: 0))  // 根の lazy に残る
    let destination = tree.apply(tree.initial, 0, 4, (a: 1, b: 5))
    let v = tree.copy(destination, from: source, 2, 3)
    XCTAssertEqual((0..<4).map { tree.get(v, $0).sum }, [6, 7, 30, 9])
    // コピーした版をさらに更新しても、コピー元は変わらない
    let w = tree.apply(v, 1, 4, (a: 0, b: 1))
    XCTAssertEqual((0..<4).map { tree.get(w, $0).sum }, [6, 1, 1, 1])
    XCTAssertEqual((0..<4).map { tree.get(source, $0).sum }, [10, 20, 30, 40])
  }

  func test_randomHistoryAgainstArrays() {
    let mod = AffineSum.mod
    var rng = Xorshift(seed: 5)
    for n in [1, 2, 3, 8, 13, 31] {
      let first = (0..<n).map { _ in Int.random(in: 0..<mod, using: &rng) }
      var tree = Tree(first.map { (sum: $0, size: 1) })
      var versions = [tree.initial]
      var arrays = [first]
      let q = 300
      for _ in 0..<q {
        // 過去のどの版からでも作れる
        let from = Int.random(in: 0..<versions.count, using: &rng)
        let l = Int.random(in: 0...n, using: &rng)
        let r = Int.random(in: l...n, using: &rng)
        var a = arrays[from]
        if Bool.random(using: &rng) {
          let f = (a: Int.random(in: 0..<mod, using: &rng), b: Int.random(in: 0..<mod, using: &rng))
          versions.append(tree.apply(versions[from], l, r, f))
          for i in l..<r { a[i] = (f.a * a[i] + f.b) % mod }
        } else {
          let source = Int.random(in: 0..<versions.count, using: &rng)
          versions.append(tree.copy(versions[from], from: versions[source], l, r))
          for i in l..<r { a[i] = arrays[source][i] }
        }
        arrays.append(a)

        let check = Int.random(in: 0..<versions.count, using: &rng)
        let ql = Int.random(in: 0...n, using: &rng)
        let qr = Int.random(in: ql...n, using: &rng)
        let expected = arrays[check][ql..<qr].reduce(0) { ($0 + $1) % mod }
        XCTAssertEqual(sum(tree, versions[check], ql, qr), expected, "n=\(n) v=\(check) [\(ql), \(qr))")
      }
      // 全版を最後にもう一度照合する（後の操作で前の版が壊れていない）
      for (v, a) in zip(versions, arrays) {
        for i in 0..<n { XCTAssertEqual(tree.get(v, i).sum, a[i]) }
      }
      // 1 回の操作で作るノードは O(log N)。境界の経路 2 本の各ノードで、自分と伝播先を高々 5 個
      let height = n == 1 ? 1 : Int.bitWidth - (n - 1).leadingZeroBitCount + 1
      XCTAssertLessThanOrEqual(tree.nodeCount, (2 * n - 1) + q * 10 * height)
    }
  }

  func test_releasesAllElements() {
    // 参照を持つ要素で版を重ね、木が消えた後に残っていないか確かめる
    let tracker = LazyTracker()
    for n in [1, 2, 5, 8] {
      do {
        var tree = PersistentLazySegTree<FirstLazyToken>(
          (0..<n).map { LazyItem(id: $0, token: LazyToken(tracker)) })
        var versions = [tree.initial]
        for i in 0..<100 {
          let l = i % n
          let r = min(n, l + 2)
          let v = versions[i / 2]
          // 作用にも参照を持たせ、ノードの lazy に残るものも数える
          versions.append(
            i.isMultiple(of: 2)
              ? tree.apply(v, l, r, LazyToken(tracker))
              : tree.copy(v, from: versions[i / 3], l, r))
        }
        // 区間全体のコピーはコピー元の根を指すだけなので、ノード数は操作回数より少ないことがある
        XCTAssertGreaterThan(tree.nodeCount, 2 * n - 1)
        XCTAssertEqual(tree.prod(tree.initial, 0, n).id, 0)
      }
      XCTAssertEqual(tracker.alive, 0, "n=\(n)")
    }
  }

  func test_emptyInput() {
    var tree = Tree([])
    let v = tree.apply(tree.initial, 0, 0, (a: 2, b: 3))
    XCTAssertEqual(tree.copy(v, from: tree.initial, 0, 0), v)
    XCTAssertEqual(tree.prod(v, 0, 0).sum, 0)
  }
}

private final class LazyTracker {
  var alive = 0
}

private final class LazyToken {
  let tracker: LazyTracker

  init(_ tracker: LazyTracker) {
    self.tracker = tracker
    tracker.alive += 1
  }

  deinit { tracker.alive -= 1 }
}

private struct LazyItem {
  var id: Int
  var token: LazyToken?
}

/// 左から見て最初の、token を持つ要素。作用は値を変えず、参照を持つだけ。
private enum FirstLazyToken: LazySegTreeOperator {
  static var e: LazyItem { LazyItem(id: -1, token: nil) }
  static func op(_ x: LazyItem, _ y: LazyItem) -> LazyItem { x.token == nil ? y : x }
  static func mapping(_ f: LazyToken?, _ x: LazyItem) -> LazyItem { x }
  static func composition(_ f: LazyToken?, _ g: LazyToken?) -> LazyToken? { f ?? g }
  static var id: LazyToken? { nil }
}
