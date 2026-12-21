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

  func testMaybeMapAlias() {
    XCTAssertEqual(["3", "1"].maybeMap { Int($0) }, [3, 1])
    XCTAssertEqual([Int]().maybeMap { $0 }, [])
    let input = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(input.maybeMap { $0 == 0 ? nil : $0 })
    XCTAssertEqual(input.next(), 3)
    enum Failure: Error { case stop }
    XCTAssertThrowsError(try [1].maybeMap { _ -> Int? in throw Failure.stop })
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

  // 転置。値が nil でも、行末を示す外側の nil とは区別する。
  func testNilElementAndEarlyEndOfRow() {
    let rows: [[Int?]] = [[nil, 1], [2], [3, 4]]
    var iterators = rows.map { $0.makeIterator() }
    let indices = Array(iterators.indices)
    let first: [Int?]? = indices.maybeCollect { iterators[$0].next() }
    XCTAssertEqual(first, [nil, 2, 3])
    XCTAssertNil(indices.maybeCollect { iterators[$0].next() })
    XCTAssertEqual(iterators[2].next()!, 4)
  }
}
