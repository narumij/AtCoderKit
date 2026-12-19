import XCTest

final class DijkstraTests: XCTestCase {

  func test_skipsStaleEntriesAndEqualDistances() {
    var visits = Array(repeating: 0, count: 4)
    let dist = dijkstra(count: 4, from: 0, initial: 0, infinity: Int.max) { v, d, relax in
      visits[v] += 1
      switch v {
      case 0:
        relax(1, d + 8)
        relax(2, d + 2)
      case 2:
        relax(1, d + 1)
        relax(1, d + 1)
      default:
        break
      }
    }
    XCTAssertEqual(dist, [0, 3, 2, .max])
    XCTAssertEqual(visits, [1, 1, 1, 0])
  }

  func test_ABC192E_waitsForDepartureAndAllowsImmediateTransfer() {
    let graph = [[], [(2, 3, 5)], [(0, 2, 4)]]
    let dist = dijkstra(count: 3, from: 1, initial: 1, infinity: Int.max) { v, d, relax in
      for (to, t, k) in graph[v] {
        relax(to, (d + k - 1) / k * k + t)
      }
    }
    XCTAssertEqual(dist, [10, 1, 8])
  }

  func test_fractionalDistances() {
    let dist = dijkstra(count: 3, from: 0, initial: 0, infinity: Double.infinity) { v, d, relax in
      if v == 0 {
        relax(1, d + 0.5)
      }
    }
    XCTAssertEqual(dist, [0, 0.5, .infinity])
  }

  func test_minimizesLargestEdgeWithoutAddition() {
    enum Cost: Int, Comparable {
      case low, medium, high, unreachable

      static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
      }
    }

    let dist = dijkstra(count: 3, from: 0, initial: Cost.low, infinity: .unreachable) { v, d, relax in
      if v == 0 {
        relax(1, max(d, .high))
        relax(2, max(d, .medium))
      } else if v == 2 {
        relax(1, max(d, .low))
      }
    }
    XCTAssertEqual(dist, [.low, .medium, .medium])
  }
}
