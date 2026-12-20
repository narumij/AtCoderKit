import AlgorithmsExtra
import XCTest

final class EffectTraversalTests: XCTestCase {
  private enum Failure: Error { case invalid, overflow }
  private typealias Number = Result<Int, Failure>

  func testFold() {
    let xs = [1, 2, 3]
    XCTAssertEqual(xs.compactReduce(0) { $0 + $1 }, 6)
    XCTAssertEqual(xs.resultReduce(0) { Number.success($0 + $1) }, .success(6))
    XCTAssertEqual(Array(xs.flatReduce(0) { [$0 + $1] }), [6])
    XCTAssertNil([Int.max, 2, 0].compactReduce(1) {
      let (value, overflow) = $0.multipliedReportingOverflow(by: $1)
      return overflow ? nil : value
    })
  }

  func testStopAtFirstFailure() {
    var input = [1, 0, 3].makeIterator()
    let xs = AnySequence { AnyIterator { input.next() } }
    XCTAssertNil(xs.compactCollect { $0 == 0 ? nil : $0 })
    XCTAssertEqual(input.next(), 3)
    var visited = [Int]()
    let result = [1, 0, 3].resultReduce(0) { sum, x -> Number in
      visited.append(x)
      return x == 0 ? .failure(.invalid) : .success(sum + x)
    }
    XCTAssertEqual(result, .failure(.invalid))
    XCTAssertEqual(visited, [1, 0])
  }

  func testSequenceAndTraverse() {
    XCTAssertEqual(["3", "1"].compactCollect { Int($0) }, [3, 1])
    XCTAssertNil([1, nil, 2].compactCollect())
    XCTAssertEqual([1, 2].resultCollect { Number.success(2 * $0) }, .success([2, 4]))
    XCTAssertEqual([Number.failure(.invalid), .failure(.overflow)].resultCollect(),
                   .failure(.invalid))
    let xs = [1, 2]
    let choices = { (x: Int) in [x, -x] }
    let rows = Array(xs.flatCollect(choices))
    XCTAssertEqual(rows, [[1, 2], [1, -2], [-1, 2], [-1, -2]])
    XCTAssertEqual(rows, Array(xs.map(choices).cartesianProduct()))
    XCTAssertEqual(Array(xs.flatCollect { [$0, $0] }).count, 4)
    XCTAssertTrue(Array(xs.flatCollect { $0 == 1 ? [1] : [] }).isEmpty)
  }

  func testCollectWithIdentity() {
    let values: [Int?] = [1, 2]
    let results: [Number] = [.success(1), .success(2)]
    let axes = [[1, 2], [3, 4]]
    XCTAssertEqual(values.compactCollect(), values.compactCollect { $0 })
    XCTAssertEqual(results.resultCollect(), results.resultCollect { $0 })
    XCTAssertEqual(Array(axes.flatCollect()), Array(axes.flatCollect { $0 }))
    XCTAssertEqual(Array(axes.flatCollect()), Array(axes.cartesianProduct()))
  }

  func testFailureStopsBeforeNextElement() {
    var visited = [Int]()
    let value = [1, 2, 3].compactReduce(0) { sum, x -> Int? in
      visited.append(x)
      return x == 2 ? nil : sum + x
    }
    XCTAssertNil(value)
    XCTAssertEqual(visited, [1, 2])
    visited = []
    let result = [1, 2, 3].resultCollect { x -> Number in
      visited.append(x)
      return x == 2 ? .failure(.invalid) : .success(x)
    }
    XCTAssertEqual(result, .failure(.invalid))
    XCTAssertEqual(visited, [1, 2])
  }

  func testEmptyInput() {
    XCTAssertEqual([Int]().compactReduce(7) { $0 + $1 }, 7)
    XCTAssertEqual([Int]().resultReduce(7) { Number.success($0 + $1) }, .success(7))
    XCTAssertEqual([Int?]().compactCollect(), [])
    XCTAssertEqual([Number]().resultCollect(), .success([]))
    XCTAssertEqual(Array([Int]().flatCollect { [$0] }), [[]])
  }
}
