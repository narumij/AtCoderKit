import AlgorithmsExtra
import XCTest

final class FlatTransduceTests: XCTestCase {
  func testEmptyAndOrder() {
    func step(_ sum: Int, _ x: Int) -> [(Int, Bool)] { [(sum, false), (sum + x, true)] }
    let empty = Array([Int]().lazy.flatTransduce(7, step))
    XCTAssertEqual(empty.map { $0.accumulator }, [7])
    XCTAssertEqual(empty.map { $0.outputs }, [[]])
    let rows = Array([1, 2].lazy.flatTransduce(0, step))
    XCTAssertEqual(rows.map { $0.accumulator }, [0, 2, 1, 3])
    XCTAssertEqual(rows.map { $0.outputs }, [[false, false], [false, true], [true, false], [true, true]])
  }

  func testOnlyExpandRequestedBranches() {
    var visited = [Int]()
    let paths = [0, 1].lazy.flatTransduce(0) { state, depth -> [(Int, Int)] in
      visited.append(state)
      if depth == 0 { return [(1, 7), (2, 7), (3, 7)] }
      return state == 1 ? [] : [(state, state)]
    }
    XCTAssertTrue(visited.isEmpty)
    var iterator = paths.makeIterator()
    XCTAssertEqual(iterator.next()?.outputs, [7, 2])
    XCTAssertEqual(visited, [0, 1, 2])
    XCTAssertEqual(iterator.next()?.outputs, [7, 3])
    XCTAssertNil(iterator.next())
  }

  func testLongSinglePath() {
    let n = 4096
    let paths = (0..<n).lazy.flatTransduce(0) { s, i in [(s + i, s + i)] }
    var it = paths.makeIterator()
    XCTAssertEqual(it.next()?.outputs, (0..<n).map { $0 * ($0 + 1) / 2 })
    XCTAssertNil(it.next())
  }
}
