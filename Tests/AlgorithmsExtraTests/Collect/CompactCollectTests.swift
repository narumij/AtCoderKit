import AlgorithmsExtra
import XCTest

final class CompactCollectTests: XCTestCase {
  func testCollect() {
    XCTAssertEqual(["3", "1"].compactCollect { Int($0) }, [3, 1])
    XCTAssertNil([1, nil, 2].compactCollect())
    XCTAssertEqual([Int?]().compactCollect(), [])
    let values: [Int?] = [1, 2]
    XCTAssertEqual(values.compactCollect(), values.compactCollect { $0 })
  }

  func testStopsAtNil() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.compactCollect { $0 == 0 ? nil : $0 })
    XCTAssertEqual(input.next(), 3)
  }

  func testThrowStopsBeforeNextInput() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try input.compactCollect { x -> Int? in
      if x == 2 { throw Failure.stop }
      return x
    }) { error in
      XCTAssertEqual(error as? Failure, .stop)
    }
    XCTAssertEqual(input.next(), 3)
  }
}
