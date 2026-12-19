@testable import AtCoderAdditionals
import XCTest

final class RollingHashTests: XCTestCase {

  func test_equalSubstringsAtDifferentOffsetsAndAcrossInputs() {
    let hash = RollingHash("abracadabra".utf8)
    XCTAssertEqual(hash[0..<4], hash[7..<11])
    XCTAssertEqual(hash[7..<11], RollingHash("abra".utf8)[0..<4])
    XCTAssertNotEqual(hash[0..<1], hash[1..<2])
  }

  func test_emptyRangesHaveZeroHash() {
    XCTAssertEqual(RollingHash("".utf8)[0..<0], 0)
    let hash = RollingHash("abc".utf8)
    for i in 0...3 {
      XCTAssertEqual(hash[i..<i], 0)
    }
  }

  func test_everyRangeOfASliceMatchesDirectEvaluation() {
    let bytes: [UInt8] = [42, 0, 255, 1, 0, 2, 254, 3, 0, 255, 4, 5]
    let slice = bytes.dropFirst()
    let hash = RollingHash(slice)
    let modulus = (UInt128(1) << 61) - 1
    for l in 0..<slice.count {
      var expected: UInt128 = 0
      for r in l..<slice.count {
        let byte = slice[slice.startIndex + r]
        expected = (expected * UInt128(RollingHash.base) + UInt128(byte) + 1) % modulus
        XCTAssertEqual(hash[l..<(r + 1)], UInt64(expected))
      }
    }
  }

  func test_rangeExpressions() {
    let hash = RollingHash("abracadabra".utf8)
    let pattern = RollingHash("abra".utf8)
    XCTAssertEqual(hash.count, 11)
    XCTAssertEqual(hash[..<4], hash[7...])
    XCTAssertEqual(hash[7...], pattern[...])
    XCTAssertEqual(hash[0...3], hash[7..<11])
    XCTAssertEqual(hash[...3], hash[0..<4])
    XCTAssertEqual(hash[hash.count...], 0)
    XCTAssertEqual(RollingHash("".utf8)[...], 0)
  }

  func test_singlePassSequence() {
    var bytes = "abc".utf8.makeIterator()
    let hash = RollingHash(AnyIterator { bytes.next() })
    XCTAssertEqual(hash.count, 3)
    XCTAssertEqual(hash[1..<3], RollingHash("bc".utf8)[...])
  }
}
