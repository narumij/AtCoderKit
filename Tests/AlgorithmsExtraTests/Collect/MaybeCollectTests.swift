import AlgorithmsExtra
import XCTest

final class MaybeCollectTests: XCTestCase {
  func testCollect() {
    XCTAssertEqual(["3", "1"].maybeCollect { Int($0) }, [3, 1])
    XCTAssertNil([1, nil, 2].maybeCollect())
    XCTAssertEqual([Int?]().maybeCollect(), [])
    let values: [Int?] = [1, 2]
    XCTAssertEqual(values.maybeCollect(), values.maybeCollect { $0 })
  }

  func testStopsAtNil() {
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.maybeCollect { $0 == 0 ? nil : $0 })
    XCTAssertEqual(input.next(), 3)
  }

  func testThrowStopsBeforeNextInput() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try input.maybeCollect { x -> Int? in
      if x == 2 { throw Failure.stop }
      return x
    }) { error in
      XCTAssertEqual(error as? Failure, .stop)
    }
    XCTAssertEqual(input.next(), 3)
  }
}
