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

extension WeightedAdjacencyListTests {
  // ABC320 D で原点から位置が決まる人だけを求める。
  func testRelativePositions() {
    typealias Point = SIMD2<Int>
    let g = [[(1, Point(2, -3))], [(0, Point(-2, 3)), (2, Point(1, 2))], [], []]
    XCTAssertEqual(g.propagatedValues(from: 0, initial: Point.zero, &+),
                   [.zero, Point(2, -3), Point(3, -1), nil])
  }

  func testComponentConstraints() {
    let g = [[(1, 4)], [(0, -4)], [(3, -3)], [(2, 3)], []]
    XCTAssertEqual(g.propagatedValues(initial: 0, +), [0, 4, 0, -3, 0])
    let xor = [[(1, 6), (2, 5)], [(2, 3)], []]
    XCTAssertEqual(xor.propagatedValues(initial: 0, ^), [0, 6, 5])
    XCTAssertNil(xor.propagatedValues(initial: 0, +))
    XCTAssertNil([[(0, 1)]].propagatedValues(initial: 0, +))
  }
}

extension WeightedAdjacencyListTests {
  func testInitialCosts() {
    let g = [[(1, 4)], [(2, 3)], [], [(1, 1)], []]
    let seeds = [(0, 0), (3, 9), (3, 1), (3, 2), (2, 8)]
    XCTAssertEqual(g.distances(fromAnyOf: seeds), [0, 2, 5, 1, nil])
    XCTAssertEqual(g.distances(fromAnyOf: [(Int, Int)]()), [nil, nil, nil, nil, nil])
    XCTAssertEqual(g.distances(fromAnyOf: seeds, arrival: max), [0, 1, 3, 1, nil])
  }
}

extension WeightedAdjacencyListTests {
  func testABC441D() {
    let g = [[(1, 20), (2, 70)], [(0, 30), (4, 10)], [(1, 10), (3, 30), (4, 20)], [], [(0, 70)]]
    var result = Set<Int>()
    g.forEachWalk(from: 0, steps: 3) { v, cost in
      if (80...100).contains(cost) { result.insert(v + 1) }
    }
    XCTAssertEqual(result.sorted(), [1, 5])
  }

  func testWalkMultiplicity() {
    let g = [[(0, 2), (0, 3), (1, 1)], []]
    var costs = [Int]()
    g.forEachWalk(from: 0, steps: 2) { _, cost in costs.append(cost) }
    XCTAssertEqual(costs, [4, 5, 3, 5, 6, 4])
    g.forEachWalk(from: 1, steps: 0) { v, cost in
      XCTAssertEqual(v, 1)
      costs.append(cost)
    }
    XCTAssertEqual(costs.last, 0)
  }
}

extension WeightedAdjacencyListTests {
  // ABC363 E。外周からの経路で最高標高が最小になるものを選ぶ。
  func testFloodFromPerimeter() {
    let heights = [5, 4, 5, 3, 1, 6, 5, 4, 5]
    let g = heights.indices.map { v in
      heights.indices.filter { u in
        abs(v / 3 - u / 3) + abs(v % 3 - u % 3) == 1
      }.map { ($0, heights[$0]) }
    }
    let starts = heights.indices.filter { $0 != 4 }.map { ($0, heights[$0]) }
    XCTAssertEqual(g.distances(fromAnyOf: starts, arrival: max)[4], 3)
  }
}

extension WeightedAdjacencyListTests {
  func test_shortestPathsUpdateParentsOnlyOnImprovement() {
    let g = [[(1, 9), (2, 2)], [(3, 0)], [(1, 1), (1, 5)], [(1, 0)], []]
    let paths = g.shortestPaths(from: 0)
    XCTAssertEqual(paths.distances, g.distances(from: 0))
    XCTAssertEqual(paths.parents, [nil, 2, 0, 1, nil])
    XCTAssertEqual(paths.path(to: 3), [0, 2, 1, 3])
    XCTAssertEqual(paths.path(to: 0), [0])
    XCTAssertNil(paths.path(to: 4))
    XCTAssertEqual([[(1, 1.5)], []].shortestPaths(from: 0).distances, [0, 1.5])
  }
}
