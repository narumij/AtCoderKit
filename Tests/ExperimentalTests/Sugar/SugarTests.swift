import XCTest

final class SugarTests: XCTestCase {
  func testBitSubscript() {
    var bits: UInt8 = 1
    bits[7] = true
    XCTAssertTrue(bits[7])
    XCTAssertEqual(bits, 129)
    bits[7] = false
    XCTAssertEqual(bits, 1)
  }

  func testRepetition() {
    XCTAssertEqual(3.range, 0..<3)
    XCTAssertEqual(3.rep { 7 }, [7, 7, 7])
    XCTAssertEqual(3.rep { $0 * 2 }, [0, 2, 4])
  }

  func testStrides() {
    XCTAssertEqual(Array(3 ..<= 1), [])
    XCTAssertEqual(Array(1 ..<= 3), [1, 2, 3])
    XCTAssertEqual(Array(3 ..>= 1), [3, 2, 1])
    XCTAssertEqual(Array(3 ..> 1), [3, 2])
  }

  func testBooleanReductions() {
    let mask = SIMD2<Int>(1, 2) .== SIMD2<Int>(1, 3)
    XCTAssertFalse(mask.all)
    XCTAssertTrue(mask.any)
    XCTAssertTrue([Bool]().all)
    XCTAssertFalse([Bool]().any)
    XCTAssertFalse([true, false].all)
    XCTAssertTrue([true, false].any)
  }

  func testSequenceOperations() {
    let values = [2, 3, 2]
    XCTAssertEqual(values.sum(), 7)
    XCTAssertEqual(values.product(), 12)
    XCTAssertEqual(values.or(), 3)
    XCTAssertEqual(values.xor(), 3)
    XCTAssertEqual(values.count(where: { $0 > 2 }), 1)
    XCTAssertEqual(values.count(2), 2)
  }
}
