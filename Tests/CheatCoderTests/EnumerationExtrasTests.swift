@testable import CheatCoder
import XCTest

final class EnumerationExtrasTests: XCTestCase {
  func testPairs() {
    XCTAssertTrue(Array([Int]().pairs()).isEmpty)
    XCTAssertTrue(Array([1].pairs()).isEmpty)
    let a = [0, 7, 7, 9][1...]
    XCTAssertEqual(a.pairs().map { [$0, $1] }, [[7, 7], [7, 9], [7, 9]])
    XCTAssertEqual(a.indices.pairs().map { [$0, $1] }, [[1, 2], [1, 3], [2, 3]])
  }

  func testRepeatedPermutations() {
    XCTAssertEqual(Array([Int]().repeatedPermutations(ofCount: 0)), [[]])
    XCTAssertEqual(Array([Int]().repeatedPermutations(ofCount: 1)), [])
    let rows = (0..<3).repeatedPermutations(ofCount: 3)
    XCTAssertEqual(Array(rows), (0..<27).map { [Int]($0, radix: 3, minimumWidth: 3) })
    let first = (0..<2).repeatedPermutations(ofCount: 100).prefix(2)
    XCTAssertEqual(first.map { $0.last! }, [0, 1])
  }

  func testDigits() {
    XCTAssertEqual([Int](0, radix: 10), [0])
    XCTAssertEqual([Int](10, radix: 3, minimumWidth: 5), [0, 0, 1, 0, 1])
    XCTAssertEqual([Int](0xAF, radix: 16, minimumWidth: 1), [10, 15])
    XCTAssertEqual([Int](UInt8.max, radix: 256, minimumWidth: 2), [0, 255])
    XCTAssertEqual([Int](UInt64.max, radix: 2), Array(repeating: 1, count: 64))
  }

  func testDigitRepresentations() {
    XCTAssertEqual([Int](123, radix: 10), [1, 2, 3])
    XCTAssertEqual([Character](123, radix: 10), ["1", "2", "3"])
    XCTAssertEqual([UInt8](123, radix: 10), [49, 50, 51])
    XCTAssertEqual(String(5, radix: 2, minimumWidth: 10), "0000000101")
    XCTAssertEqual(String(123, radix: 10, minimumWidth: 1), "123")
    XCTAssertEqual([Character](0, radix: 10, minimumWidth: 2), ["0", "0"])
    XCTAssertEqual([UInt8](0xAF, radix: 16, minimumWidth: 3), [48, 97, 102])
  }
}
