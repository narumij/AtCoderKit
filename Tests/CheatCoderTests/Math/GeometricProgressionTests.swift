import CheatCoder
import XCTest

final class GeometricProgressionTests: XCTestCase {
  func test_sumMatchesIndividualTerms() {
    for first in -5...5 {
      for ratio in -5...5 {
        var term = first
        var expected = 0
        for count in 0...10 {
          XCTAssertEqual(geometricSum(first: first, ratio: ratio, count: count), expected)
          expected += term
          term *= ratio
        }
      }
    }
  }

  func test_largeCounts() {
    XCTAssertEqual(geometricSum(first: 0, ratio: Int.max, count: Int.max), 0)
    XCTAssertEqual(geometricSum(first: 7, ratio: 0, count: Int.max), 7)
    XCTAssertEqual(geometricSum(first: 1, ratio: 1, count: Int.max), Int.max)
    XCTAssertEqual(geometricSum(first: Int.min, ratio: -1, count: Int.max), Int.min)
    XCTAssertEqual(geometricSum(first: Int.min, ratio: -1, count: 2), 0)
  }

  func test_intermediateProductCanExceedInt() {
    XCTAssertEqual(geometricSum(first: 1, ratio: 2, count: Int.bitWidth - 1), Int.max)
    XCTAssertEqual(geometricSum(first: Int.max, ratio: -2, count: 2), -Int.max)
    XCTAssertEqual(geometricSum(first: 1, ratio: Int.min, count: 2), Int.min + 1)
  }
}

extension GeometricProgressionTests {
  func test_boundedAndModularSums() {
    for a in -3...3 {
      for r in -3...3 {
        var term = a
        var sum = 0
        for n in 0...10 {
          for m in 1...12 {
            let expected = (sum % m + m) % m
            XCTAssertEqual(geometricSum(first: a, ratio: r, count: n, modulo: m), expected)
          }
          if a >= 0 && r >= 0 {
            XCTAssertEqual(geometricSum(first: a, ratio: r, count: n, upTo: sum), sum)
            if sum > 0 {
              XCTAssertNil(geometricSum(first: a, ratio: r, count: n, upTo: sum - 1))
            }
          }
          sum += term
          term *= r
        }
      }
    }
  }

  func test_largeBoundsAndModuli() {
    XCTAssertNil(geometricSum(first: 1, ratio: Int.max, count: 2, upTo: Int.max))
    XCTAssertNil(geometricSum(first: Int.max, ratio: 1, count: Int.max, upTo: Int.max))
    XCTAssertEqual(geometricSum(first: 1, ratio: 2, count: 63, upTo: Int.max), Int.max)
    XCTAssertEqual(geometricSum(first: Int.min, ratio: Int.min, count: Int.max, modulo: Int.max), Int.max - 1)
    XCTAssertEqual(geometricSum(first: 1, ratio: 1, count: Int.max, modulo: 12), Int.max % 12)
  }
}
