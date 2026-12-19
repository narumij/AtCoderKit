@testable import SwiftExtra
import XCTest

final class SIMDSequenceTests: XCTestCase {

  func test_sequenceVisitsComponentsInOrder() {
    XCTAssertEqual(Array(SIMD2<Int>(1, 2)), [1, 2])
    XCTAssertEqual(Array(SIMD3<Float>(3, 4, 5)), [3, 4, 5])
    XCTAssertEqual(Array(SIMD4<UInt8>(6, 7, 8, 9)), [6, 7, 8, 9])
  }

  func test_iteratorKeepsTheOriginalComponents() {
    var vector = SIMD3<Int>(1, 2, 3)
    var iterator = vector.makeIterator()
    vector[1] = 99
    XCTAssertEqual(iterator.next(), 1)
    XCTAssertEqual(iterator.next(), 2)
    XCTAssertEqual(iterator.next(), 3)
    XCTAssertNil(iterator.next())
    XCTAssertEqual(vector.reduce(0, +), 103)
  }
}
