import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ProductQuantileTests: XCTestCase {
  func testInvalidWidthStopsInput() {
    var stream = [2, 0, 3].makeIterator()
    XCTAssertNil(productQuantile(AnyIterator { stream.next() }, numerator: 1, denominator: 2))
    XCTAssertEqual(stream.next(), 3)
  }

  func testRelativeDigitsAgainstEverySmallProduct() {
    for k in 0...4 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: k) {
        let count = widths.reduce(1, *)
        for q in 1...9 {
          for p in 1...q {
            let rank = (p * count - 1) / q
            XCTAssertEqual(productQuantile(widths, numerator: p, denominator: q), unrankProduct(widths, at: rank))
          }
        }
      }
    }
    XCTAssertNil(productQuantile([1, 0], numerator: 1, denominator: 1))
    XCTAssertNil(productQuantile([], numerator: 0, denominator: 1))
    XCTAssertNil(productQuantile([2], numerator: 2, denominator: 1))
    XCTAssertEqual(productQuantile([Int.max, Int.max], numerator: Int.max, denominator: Int.max), [Int.max - 1, Int.max - 1])
  }

  func testMixedLengthQuantiles() {
    for n in 1...5 {
      for widths in [1, 2, 3].repeatedPermutations(ofCount: n) {
        var rows: [[Int]] = []
        for length in 1...n {
          rows.append(contentsOf: widths.prefix(length).lazy.flatCollect { 0..<$0 })
        }
        rows.sort { $0.lexicographicallyPrecedes($1) }
        for q in 1...9 {
          for p in 1...q {
            let expected = rows[(p * rows.count - 1) / q]
            XCTAssertEqual(productPrefixQuantile(widths, numerator: p, denominator: q), expected, "\(widths), \(p)/\(q)")
          }
        }
      }
    }
  }

  // ARC084 E。各桁は 0 始まりなので、提出時は 1 を足す。
  func testFiniteEncyclopedia() throws {
    XCTAssertNil(productPrefixQuantile([], numerator: 1, denominator: 2))
    XCTAssertNil(productPrefixQuantile([2, 0], numerator: 1, denominator: 2))
    XCTAssertEqual(productPrefixQuantile([3, 3], numerator: 1, denominator: 2), [1, 0])
    let n = 300_000
    let unary = try XCTUnwrap(productPrefixQuantile(Array(repeating: 1, count: n), numerator: 1, denominator: 2))
    XCTAssertEqual(unary.count, n / 2)
    let wide = try XCTUnwrap(productPrefixQuantile(Array(repeating: n, count: n), numerator: 1, denominator: 2))
    XCTAssertEqual(wide.first, n / 2 - 1)
    XCTAssertEqual(wide.count, n)
    XCTAssertTrue(wide.dropFirst().allSatisfy { $0 == n - 1 })
    let huge = [Int.max, Int.max, Int.max]
    XCTAssertEqual(productPrefixQuantile(huge, numerator: 1, denominator: Int.max), [0, Int.max - 1, Int.max - 1])
  }
}
