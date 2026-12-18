@testable import CheatCoder
import XCTest

final class WarshallFloydTests: XCTestCase {

  func test_ABC208D() {
    let inf = Int.max
    let d = [[0, 3, inf], [inf, 0, 2], [inf, inf, 0]]
    let shortest = [[0, 3, 5], [inf, 0, 2], [inf, inf, 0]]
    XCTAssertEqual(warshallFloyd(d, infinity: inf), shortest)
    let stages = warshallFloydStages(d, infinity: inf)
    XCTAssertEqual(Array(stages), [d, d, shortest, shortest])
    let total = stages.lazy.dropFirst().joined().joined().filter { $0 != inf }.reduce(0, +)
    XCTAssertEqual(total, 25)
  }

  func test_negativeEdgesDoNotMakeUnreachablePathsFinite() {
    let inf = Int.max
    let d = [[0, -3, inf], [inf, 0, -2], [inf, inf, 0]]
    let expected = [[0, -3, -5], [inf, 0, -2], [inf, inf, 0]]
    XCTAssertEqual(warshallFloyd(d, infinity: inf), expected)
  }

  func test_multipleIntermediateVertices() {
    let inf = Double.infinity
    let d = [[0, 1.5, inf, 8], [inf, 0, 2, inf], [inf, inf, 0, 1], [inf, inf, inf, 0]]
    XCTAssertEqual(warshallFloyd(d, infinity: inf)[0][3], 4.5)
  }

  func test_emptyGraphHasOnlyInitialStage() {
    XCTAssertEqual(warshallFloyd([], infinity: Int.max), [])
    XCTAssertEqual(Array(warshallFloydStages([], infinity: Int.max)), [[]])
  }
}
