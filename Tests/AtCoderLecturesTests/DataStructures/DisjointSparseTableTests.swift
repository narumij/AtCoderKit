import AtCoderLectures
import XCTest

final class DisjointSparseTableTests: XCTestCase {

  func test_concatenationKeepsOrderForAllRanges() {
    // 文字列の連結は可換でもべき等でもない。長さ 2 冪の前後で段の境目を確かめる
    let letters = (0..<33).map { String(UnicodeScalar(UInt8(97 + $0 % 26))) }
    for n in [1, 2, 3, 4, 5, 7, 8, 9, 16, 17, 33] {
      let a = Array(letters.prefix(n))
      let table = DisjointSparseTable<StringConcat>(a)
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
    let table = DisjointSparseTable<IntegerSum>(a)
    XCTAssertEqual(table[0..<8], 7)
    XCTAssertEqual(table[2..<6], 9)
    XCTAssertEqual(table[5..<6], 9)
  }

  func test_emptyInput() {
    let table = DisjointSparseTable<IntegerSum>([])
    XCTAssertEqual(table.count, 0)
  }

  func test_releasesAllElements() {
    // 文字列は参照を持つ。参照型の要素で、テーブルが消えた後に残っていないか確かめる
    let tracker = LifetimeTracker()
    for n in [0, 1, 2, 5, 8, 13] {
      do {
        let a = (0..<n).map { TrackedValue($0, tracker) }
        let table = DisjointSparseTable<KeepLeft>(a)
        if n > 0 { XCTAssertEqual(table.prod(0, n).value, 0) }
      }
      XCTAssertEqual(tracker.alive, 0, "n=\(n)")
    }
  }
}
