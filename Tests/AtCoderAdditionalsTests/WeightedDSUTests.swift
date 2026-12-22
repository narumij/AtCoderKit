import AtCoderAdditionals
import XCTest

final class WeightedDSUTests: XCTestCase {
  func testGroups() {
    var empty = WeightedDSU()
    XCTAssertEqual(empty.groups(), [])
    var dsu = WeightedDSU(3)
    XCTAssertFalse(dsu.same(0, 1).0)
    dsu.merge(0, 1, 3)
    XCTAssertEqual(dsu.groups(), [[0, 1], [2]])
    XCTAssertEqual(dsu.size(1), 2)
  }

  func testDifferencesAfterCompression() {
    var dsu = WeightedDSU(5)
    dsu.merge(0, 1, 4)
    dsu.merge(2, 3, -2)
    dsu.merge(3, 4, 7)
    let root = dsu.merge(1, 3, 5)
    XCTAssertEqual(root, 2)
    XCTAssertEqual(dsu.leader(1).1, -7)
    XCTAssertEqual(dsu.same(0, 4).1, 16)
    XCTAssertEqual(dsu.same(4, 0).1, -16)
    XCTAssertEqual(dsu.merge(0, 4, 99), root)
    XCTAssertEqual(dsu.same(0, 4).1, 16)
    XCTAssertTrue(dsu.same(0, 4).0)
  }

  func testClone() {
    var original = WeightedDSU(3)
    original.merge(0, 1, 7)
    var copy = original.clone()
    copy.merge(1, 2, -4)
    XCTAssertEqual(copy.same(0, 2).1, 3)
    XCTAssertFalse(original.same(0, 2).0)
  }
}
