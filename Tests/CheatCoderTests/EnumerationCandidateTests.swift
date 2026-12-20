import AtCoderKit
@testable import CheatCoder
import XCTest

final class EnumerationCandidateTests: XCTestCase {
  func testDigitConversionStopsAtFailure() {
    var input = [2, 5, 6, 7].makeIterator()
    XCTAssertNil(UInt8(digits: AnyIterator { input.next() }, radix: 10))
    XCTAssertEqual(input.next(), 7)
    XCTAssertEqual(UInt8(digits: [0, 0, 255], radix: 256), 255)
    XCTAssertNil(UInt8(digits: [1, 0], radix: 256))
    XCTAssertNil(Int8(digits: [128], radix: 256))
    XCTAssertNil(Int8(digits: [0, -1], radix: 10))
  }

  func testOneEditAgainstDynamicProgramming() {
    let words = (0...4).flatMap { [0, 1].repeatedPermutations(ofCount: $0) }
    for s in words {
      for t in words {
        XCTAssertEqual(s.isWithinOneEdit(of: t), s.editDistance(to: t) <= 1, "\(s), \(t)")
      }
    }
    XCTAssertTrue("abcd".utf8.isWithinOneEdit(of: "abXcd".utf8))
    XCTAssertFalse("ab".isWithinOneEdit(of: "ba"))
  }

  func testABC306B() {
    let bits = [1, 0, 1, 1] + Array(repeating: 0, count: 60)
    XCTAssertEqual(UInt64(digits: bits.reversed(), radix: 2), 13)
    XCTAssertEqual(UInt64(digits: repeatElement(1, count: 64), radix: 2), UInt64.max)
    XCTAssertNil(UInt64(digits: repeatElement(1, count: 65), radix: 2))
  }

  func testDigitRoundTrip() {
    for base in [2, 3, 10, 16, 256, 257] {
      for n in UInt8.min...UInt8.max {
        let digits = [Int](n, radix: base, minimumWidth: 4)
        XCTAssertEqual(UInt8(digits: digits, radix: base), n)
      }
    }
    XCTAssertNil(UInt8(digits: [2, 5, 6], radix: 10))
    XCTAssertNil(Int(digits: [], radix: 10))
    XCTAssertNil(Int(digits: [1, 2], radix: 2))
    XCTAssertNil(Int(digits: [-1], radix: 10))
    XCTAssertNil(Int(digits: [0], radix: 1))
  }

  @available(*, deprecated)
  func testValueSubsets() {
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 0...)), [[], [7], [7], [7, 7]])
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 1...)), [[7], [7], [7, 7]])
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 2)), [[7, 7]])
    let values = [3, 2, 1].組合せ(ofCount: 1...).compactMap { Int(桁列: $0, 基数: 10) }
    XCTAssertEqual(values.sorted(), [1, 2, 3, 21, 31, 32, 321])
  }
}
