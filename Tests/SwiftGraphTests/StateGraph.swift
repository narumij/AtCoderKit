import SwiftGraph
import XCTest

final class StateGraphTests: XCTestCase {
  func testImplicitStates() {
    let d = distances(from: 0) { mask in [mask ^ 1, mask ^ 2] }
    XCTAssertEqual(d, [0: 0, 1: 1, 2: 1, 3: 2])
  }

  func testFreeSwitch() {
    // 1 への直接移動より 2 経由の方が安い。
    let edges = [[(1, 1), (2, 0)], [(3, 1)], [(1, 0), (0, 0)], []]
    let d = zeroOneDistances(from: 0) { edges[$0] }
    XCTAssertEqual(d, [0: 0, 1: 0, 2: 0, 3: 1])
  }
}

extension StateGraphTests {
  func testMultipleSources() {
    var calls = 0
    let d = distances(fromAnyOf: [0, 3, 0]) { mask in
      calls += 1
      return [mask ^ 1, mask ^ 2]
    }
    XCTAssertEqual(d, [0: 0, 1: 1, 2: 1, 3: 0])
    XCTAssertEqual(calls, 4)
  }
}
