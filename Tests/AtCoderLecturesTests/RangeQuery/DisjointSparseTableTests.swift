@testable import AtCoderLectures
import XCTest

final class DisjointSparseTableTests: XCTestCase {

  private enum Concat: DisjointSparseTableOperator {
    static func op(_ x: String, _ y: String) -> String { x + y }
  }

  private enum Sum: DisjointSparseTableOperator {
    static func op(_ x: Int, _ y: Int) -> Int { x + y }
  }

  func test_concatenationKeepsOrderForAllRanges() {
    // 文字列の連結は可換でもべき等でもない。長さ 2 冪の前後で段の境目を確かめる
    let letters = (0..<33).map { String(UnicodeScalar(UInt8(97 + $0 % 26))) }
    for n in [1, 2, 3, 4, 5, 7, 8, 9, 16, 17, 33] {
      let a = Array(letters.prefix(n))
      let table = DisjointSparseTable<Concat>(a)
      XCTAssertEqual(table.count, n)
      for l in 0..<n {
        for r in (l + 1)...n {
          XCTAssertEqual(table.prod(l, r), a[l..<r].joined(), "n=\(n) [\(l), \(r))")
        }
      }
    }
  }

  func test_sumAndSubscript() {
    let a = [3, -1, 4, 1, -5, 9, 2, -6]
    let table = DisjointSparseTable<Sum>(a)
    XCTAssertEqual(table[0..<8], 7)
    XCTAssertEqual(table[2..<6], 9)
    XCTAssertEqual(table[5..<6], 9)
  }

  func test_emptyInput() {
    let table = DisjointSparseTable<Sum>([])
    XCTAssertEqual(table.count, 0)
  }

  func test_releasesAllElements() {
    // 文字列は参照を持つ。参照型の要素で、テーブルが消えた後に残っていないか確かめる
    let tracker = Tracker()
    for n in [0, 1, 2, 5, 8, 13] {
      do {
        let a = (0..<n).map { Tag($0, tracker) }
        let table = DisjointSparseTable<KeepLeft>(a)
        if n > 0 { XCTAssertEqual(table.prod(0, n).id, 0) }
      }
      XCTAssertEqual(tracker.alive, 0, "n=\(n)")
    }
  }
}

private final class Tracker {
  var alive = 0
}

private final class Tag {
  let id: Int
  let tracker: Tracker

  init(_ id: Int, _ tracker: Tracker) {
    self.id = id
    self.tracker = tracker
    tracker.alive += 1
  }

  deinit { tracker.alive -= 1 }
}

private enum KeepLeft: DisjointSparseTableOperator {
  static func op(_ x: Tag, _ y: Tag) -> Tag { x }
}
