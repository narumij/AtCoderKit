@testable import AlgorithmsAdvance
import XCTest

final class SortedRankedPathsTests: XCTestCase {
  func test_skipPrunedBranchesAndStopAtMissingKey() {
    let paths = SortedRankedPaths<Int, Int>(root: 0, endings: { $0 == 0 ? 0 : 1 }) { v in
      XCTAssertEqual(v, 0)
      return [(0, 1, 1), (1, 2, 0), (2, 3, 1)]
    }
    var iterator = [1, 2].makeIterator()
    let stream = AnySequence { AnyIterator { iterator.next() } }
    XCTAssertEqual(paths.prefixRange(stream), 1..<1)
    XCTAssertEqual(iterator.next(), 2)
    XCTAssertEqual(paths.bisectRight([1]), 1)
    XCTAssertEqual(paths.prefixRange([2]), 1..<2)
  }

  // ABC387 C — 桁数、先頭の数字、残りの数字の順に枝を選ぶ。
  func test_snakeNumbers() {
    typealias State = (left: Int, limit: Int)
    func power(_ base: Int, _ exponent: Int) -> Int {
      (0..<exponent).reduce(1) { value, _ in value * base }
    }
    let paths = SortedRankedPaths<State, Int>(root: (-1, 0), endings: { $0.left == 0 ? 1 : 0 }) { s in
      if s.left < 0 {
        return (2...19).map { length in
          let size = (1...9).reduce(0) { $0 + power($1, length - 1) }
          return (length, (length, 0), size)
        }
      }
      if s.left == 0 { return [] }
      if s.limit == 0 {
        return (1...9).map { d in (d, (s.left - 1, d), power(d, s.left - 1)) }
      }
      let size = power(s.limit, s.left - 1)
      return (0..<s.limit).map { d in (d, (s.left - 1, s.limit), size) }
    }

    func key(_ n: Int) -> [Int] {
      let digits = String(n).map { $0.wholeNumberValue! }
      return [digits.count] + digits
    }
    XCTAssertEqual(paths.bisectRight(key(202)) - paths.bisectLeft(key(35)), 42)
    var count = 0
    for n in 0...1_000 {
      let digits = key(n).dropFirst()
      XCTAssertEqual(paths.bisectLeft(key(n)), count)
      if n >= 10 && digits.dropFirst().allSatisfy({ $0 < digits.first! }) { count += 1 }
      XCTAssertEqual(paths.bisectRight(key(n)), count)
    }
    let upper = key(1_000_000_000_000_000_000)
    XCTAssertEqual(paths.bisectRight(upper) - paths.bisectLeft(upper), 1)
  }
}
