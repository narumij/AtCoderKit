import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ContestSurveyTests: XCTestCase {
  func testARC114A() {
    let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47]
    let products = primes.subsetReductions(1, *)
    func solve(_ a: [Int]) -> Int? {
      products.lazy.filter { y in
        a.allSatisfy { x in primes.contains { x % $0 == 0 && y % $0 == 0 } }
      }.min()
    }
    XCTAssertEqual(solve([4, 3]), 6)
    XCTAssertEqual(solve([47]), 47)
  }

  func testAGC001C() {
    let g = [[1, 5], [0, 2, 3], [1], [1], [5], [0, 4]]
    func solve(_ k: Int) -> Int {
      let centers = g.indices.flatMap { v -> [[Int]] in
        if k.isMultiple(of: 2) { return [[v]] }
        return g[v].filter { v < $0 }.map { [v, $0] }
      }
      let kept = centers.map { roots in
        breadthFirst(from: roots, through: k / 2) { g[$0] }.reduce(0) { n, _ in n + 1 }
      }
      return g.count - kept.max()!
    }
    XCTAssertEqual(solve(2), 2)
    XCTAssertEqual(solve(5), 0)
  }

  func testAGC009B() throws {
    func solve(_ winners: [Int]) throws -> Int {
      let children = winners.indices.grouped { winners[$0] }
      return try memoizedDFS(1) { v in
        (children[v] ?? []).map { $0 + 2 }
      } combine: { _, depths in
        depths.sorted().reduce(0) { max($0, $1) + 1 }
      }
    }
    XCTAssertEqual(try solve([1, 1, 2, 4]), 3)
    XCTAssertEqual(try solve([1, 2, 1, 3, 1, 4]), 3)
  }
}
