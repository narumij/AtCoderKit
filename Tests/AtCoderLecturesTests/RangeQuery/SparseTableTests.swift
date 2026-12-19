@testable import AtCoderLectures
import XCTest

final class SparseTableTests: XCTestCase {

  private enum Min: RangeQueryOperator {
    static func op(_ x: Int, _ y: Int) -> Int { Swift.min(x, y) }
  }

  private enum GCD: RangeQueryOperator {
    static func op(_ x: Int, _ y: Int) -> Int {
      var (a, b) = (x, y)
      while b != 0 { (a, b) = (b, a % b) }
      return a
    }
  }

  /// 最初に現れた最小値の位置。可換でない演算として、どちらの引数を返すかで順序を確かめる。
  private enum LeftmostMin: RangeQueryOperator {
    static func op(_ x: (value: Int, index: Int), _ y: (value: Int, index: Int)) -> (
      value: Int, index: Int
    ) {
      y.value < x.value ? y : x
    }
  }

  func test_sameOperatorAcrossRangeQueries() {
    let values = [0, 5, 2, 7, 1]
    let sparse = SparseTable<Min>(values)
    let disjoint = DisjointSparseTable<Min>(values)
    let sqrtTree = SqrtTree<Min>(values)
    XCTAssertEqual(sparse.prod(1, 4), 2)
    XCTAssertEqual(disjoint.prod(1, 4), 2)
    XCTAssertEqual(sqrtTree.prod(1, 4), 2)
  }

  func test_minAgainstSliceForAllRanges() {
    // 長さが 2 冪の前後で段数の境目を確かめる
    for n in [1, 2, 3, 4, 5, 7, 8, 9, 16, 17, 33] {
      let a = (0..<n).map { ($0 * 37 + 11) % 13 }
      let table = SparseTable<Min>(a)
      XCTAssertEqual(table.count, n)
      for l in 0..<n {
        for r in (l + 1)...n {
          XCTAssertEqual(table.prod(l, r), a[l..<r].min(), "n=\(n) [\(l), \(r))")
        }
      }
    }
  }

  func test_gcdAndSubscript() {
    let a = [12, 18, 24, 36, 7, 14, 21]
    let table = SparseTable<GCD>(a)
    XCTAssertEqual(table[0..<4], 6)
    XCTAssertEqual(table[4..<7], 7)
    XCTAssertEqual(table[3..<5], 1)
    XCTAssertEqual(table[2..<3], 24)
  }

  func test_noncommutativeKeepsOrder() {
    // 同じ値が並ぶ。重なった 2 区間を左、右の順に結合していれば、最も左の位置が返る。
    let values = [3, 1, 4, 1, 5, 1, 2, 6, 1, 3]
    let table = SparseTable<LeftmostMin>(values.enumerated().map { ($1, $0) })
    for l in 0..<values.count {
      for r in (l + 1)...values.count {
        let slice = values[l..<r]
        let expected = slice.firstIndex(of: slice.min()!)!
        XCTAssertEqual(table.prod(l, r).index, expected, "[\(l), \(r))")
      }
    }
  }

  func test_emptyInput() {
    let table = SparseTable<Min>([])
    XCTAssertEqual(table.count, 0)
  }

  func test_releasesAllElements() {
    // 参照型の要素を持たせ、テーブルが消えたときに全要素が解放されるか確かめる
    let tracker = Tracker()
    for n in [0, 1, 2, 5, 8, 13] {
      do {
        let a = (0..<n).map { Box(($0 * 7) % 5, tracker) }
        let table = SparseTable<BoxMin>(a)
        if n > 0 { XCTAssertEqual(table.prod(0, n).value, 0) }
      }
      XCTAssertEqual(tracker.alive, 0, "n=\(n)")
    }
  }
}

private final class Tracker {
  var alive = 0
}

private final class Box {
  let value: Int
  let tracker: Tracker

  init(_ value: Int, _ tracker: Tracker) {
    self.value = value
    self.tracker = tracker
    tracker.alive += 1
  }

  deinit { tracker.alive -= 1 }
}

private enum BoxMin: RangeQueryOperator {
  static func op(_ x: Box, _ y: Box) -> Box { y.value < x.value ? y : x }
}
