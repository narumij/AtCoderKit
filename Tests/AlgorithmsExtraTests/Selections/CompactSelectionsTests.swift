import AtCoderKit
import XCTest

final class CompactSelectionsTests: XCTestCase {
  func testParents() {
    func depth(_ prefix: [Int], _ parent: Int) -> Int? {
      if parent == -1 { return 0 }
      return prefix.indices.contains(parent) ? prefix[parent] + 1 : nil
    }
    XCTAssertEqual([Int]().compactSelections(depth), [])
    XCTAssertEqual([-1, 0, 1, 0].compactSelections(depth), [0, 1, 2, 1])
    let input = AnyIterator([-1, 2, 0].makeIterator())
    XCTAssertNil(input.compactSelections(depth))
    XCTAssertEqual(input.next(), 0)
  }

  func testThrowStopsBeforeNextInput() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try input.compactSelections { _, x -> Int? in
      if x == 2 { throw Failure.stop }
      return x
    }) { error in
      XCTAssertEqual(error as? Failure, .stop)
    }
    XCTAssertEqual(input.next(), 3)
  }
}
