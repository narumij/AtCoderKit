import CheatCoder
import XCTest

final class IntegerIntervalsTests: XCTestCase {
  func test_signedIntervals() {
    for l in -8...8 {
      for r in l...8 {
        let range = l...r
        for d in 1...6 {
          XCTAssertEqual(range.countMultiples(of: d), range.filter { $0 % d == 0 }.count)
          for a in -6...6 {
            XCTAssertEqual(range.countCongruent(to: a, modulo: d),
                           range.filter { ($0 - a) % d == 0 }.count)
          }
        }
        XCTAssertEqual(range.countPerfectSquares(), range.filter { [0, 1, 4].contains($0) }.count)
      }
    }
  }

  func test_endpoints() {
    XCTAssertEqual((Int.min...Int.max).countMultiples(of: Int.max), 3)
    XCTAssertEqual((Int.min...Int.min).countCongruent(to: Int.max, modulo: 3), 1)
    XCTAssertEqual((UInt64.min...UInt64.max).countPerfectSquares(), 1 << 32)
    XCTAssertEqual((Int.min...0).countPerfectSquares(), 1)
  }
}
