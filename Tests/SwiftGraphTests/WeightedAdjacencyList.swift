import SwiftGraph
import XCTest

final class WeightedAdjacencyListTests: XCTestCase {
  func testDistances() {
    let g = [[(1, 9), (2, 2), (3, 5)], [(3, 0)], [(1, 1)], [], []]
    XCTAssertEqual(g.distances(from: 0), [0, 3, 2, 3, nil])
    XCTAssertEqual([[(1, 1.5)], []].distances(from: 0), [0, 1.5])
  }
}

extension WeightedAdjacencyListTests {
  func testDepartureIntervals() {
    // ABC192 E。辺の情報は (所要時間, 発車間隔)。
    let g = [[(1, (3, 1)), (2, (9, 1))], [(2, (2, 5))], []]
    let times = g.distances(from: 0, initial: 0) { time, edge in
      let (duration, interval) = edge
      return (time + interval - 1) / interval * interval + duration
    }
    XCTAssertEqual(times, [0, 3, 7])
  }
}
