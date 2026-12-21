import AlgorithmsAdvance
import XCTest

final class CappedPathsTests: XCTestCase {
  func testEverySmallPermutation() throws {
    for n in 0...6 {
      for k in 0...n {
        let exact = try XCTUnwrap(rankedPermutations(of: n, taking: k))
        let capped = try XCTUnwrap(cappedPermutations(of: n, taking: k))
        var i = 0
        while let path = exact.unrank(i) {
          XCTAssertEqual(capped.unrank(i), path)
          XCTAssertEqual(capped.firstRank(of: path), i)
          i += 1
        }
        XCTAssertNil(capped.unrank(i))
        XCTAssertNil(capped.unrank(-1))
      }
    }
  }

  func testBeyondInt() throws {
    let paths = try XCTUnwrap(cappedPermutations(of: 100, taking: 100))
    let path = try XCTUnwrap(paths.unrank(Int.max))
    XCTAssertEqual(path.sorted(), Array(0..<100))
    var rank: UInt = 0
    for (i, x) in path.enumerated() {
      rank = rank * UInt(100 - i) + UInt(path.dropFirst(i + 1).filter { $0 < x }.count)
    }
    XCTAssertEqual(rank, UInt(Int.max))
    XCTAssertEqual(paths.firstRank(of: path), Int.max)
  }

  func testEndingsBeforeChildren() {
    let paths = CappedPaths<Int, Int>(root: 0, endings: { _ in 2 }) { node, limit in
      node == 0 ? [(1, 1, 0), (2, 2, min(limit, 2))] : []
    }
    XCTAssertEqual((0..<4).compactMap(paths.unrank), [[], [], [2], [2]])
    XCTAssertNil(paths.unrank(4))
    XCTAssertEqual(paths.firstRank(of: []), 0)
    XCTAssertEqual(paths.firstRank(of: [2]), 2)
    XCTAssertNil(paths.firstRank(of: [1]))
    XCTAssertNil(paths.firstRank(of: [9]))
  }

  func testStopsBeforeOverflow() {
    let paths = CappedPaths<Int, Int>(root: 0, endings: { _ in UInt.max }) { _, _ in
      XCTFail("No child can have a representable rank")
      return []
    }
    var input = [1, 2].makeIterator()
    XCTAssertNil(paths.firstRank(of: AnyIterator { input.next() }))
    XCTAssertEqual(input.next(), 2)
  }
}
