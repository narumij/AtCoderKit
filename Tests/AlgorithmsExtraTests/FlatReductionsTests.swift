import AtCoderKit
import XCTest

final class FlatReductionsTests: XCTestCase {

  func test_singleChoiceMatchesReductions() {
    let input = [99, 1, 2, 3].dropFirst()
    let sums = input.flatReductions(10) { sum, x in CollectionOfOne(sum + x) }
    XCTAssertEqual(Array(sums), input.reductions(10, +))
  }

  func test_depthFirstOrderAndDuplicates() {
    let sums = [1, 2].flatReductions(0) { sum, x in [sum, sum + x] }
    XCTAssertEqual(Array(sums), [0, 0, 0, 2, 1, 1, 3])
    XCTAssertEqual(Array(sums), [0, 0, 0, 2, 1, 1, 3])
  }

  func test_fullDepthMatchesFlatReduce() {
    func step(_ prefix: String, _ x: String) -> AnyIterator<String> {
      let choices = prefix == "a" ? [] : [prefix + x, prefix + "-"]
      return AnyIterator(choices.makeIterator())
    }
    let input = ["a", "b", "c"]
    let all = Array(input.flatReductions("", step))
    XCTAssertEqual(all, ["", "a", "-", "-b", "-bc", "-b-", "--", "--c", "---"])
    XCTAssertEqual(all.filter { $0.count == input.count }, Array(input.flatReduce("", step)))
  }

  func test_emptyInputAndOptionalStates() {
    let empty = [Int]().flatReductions(Int?.none) { _, _ in [Int?]() }
    XCTAssertEqual(Array(empty), [nil])
    let rows = [1].flatReductions(Int?.none) { _, x in [nil, x] }
    XCTAssertEqual(Array(rows), [nil, nil, 1])
  }

  func test_stopBeforeExpandingMatchOrReadingSiblings() {
    var expanded = [String]()
    var pulled = 0
    let paths = (0..<10).flatReductions("") { prefix, _ in
      expanded.append(prefix)
      return ["a", "b"].lazy.map { letter in
        pulled += 1
        return prefix + letter
      }
    }
    XCTAssertEqual(Array(paths.prefix(1)), [""])
    XCTAssertTrue(expanded.isEmpty)
    XCTAssertEqual(paths.first { $0.count == 2 }, "aa")
    XCTAssertEqual(expanded, ["", "a"])
    XCTAssertEqual(pulled, 2)
  }

  // ABC396 D — 直接到着する経路と、もう一つの頂点を経由する経路。
  func test_minimumXorAtDifferentDepths() {
    let edges = [[(2, 1), (1, 3)], [(0, 3), (2, 5)], [(0, 1), (1, 5)]]
    typealias Path = (vertex: Int, visited: Int, xor: Int)
    let start: Path = (0, 1, 0)
    let goal = 2
    func step(_ path: Path, _: Int) -> [Path] {
      if path.vertex == goal { return [] }
      return edges[path.vertex].compactMap { vertex, weight in
        let bit = 1 << vertex
        guard path.visited & bit == 0 else { return nil }
        return (vertex, path.visited | bit, path.xor ^ weight)
      }
    }
    let steps = 1..<edges.count
    let all = steps.flatReductions(start, step)
    let costs = all.lazy.filter { $0.vertex == goal }.map(\.xor)
    XCTAssertEqual(Array(costs), [1, 6])
    XCTAssertEqual(costs.min(), 1)
    XCTAssertEqual(steps.flatReduce(start, step).map(\.xor), [6])
  }

  func test_deepSingleBranch() {
    let rows = (0..<10_000).flatReductions(0) { n, _ in CollectionOfOne(n + 1) }
    XCTAssertEqual(rows.reduce(0) { count, _ in count + 1 }, 10_001)
  }

  func test_withoutInitialMatchesReductions() {
    for input in [[Int](), [5], [5, 2, 3]] {
      let sums = input.flatReductions { x, y in CollectionOfOne(x + y) }
      XCTAssertEqual(Array(sums), input.reductions(+))
    }
  }

  func test_withoutInitialVisitsFirstElementOnce() {
    let input = [99, 1, 2, 3].dropFirst()
    var calls = 0
    let rows = input.flatReductions { x, y in
      calls += 1
      return [x + y, x - y]
    }
    XCTAssertEqual(Array(rows.prefix(1)), [1])
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(rows), [1, 3, 6, 0, -1, 2, -4])
    XCTAssertEqual(calls, 3)
  }

  func test_nilIsAValidFirstElement() {
    let input: [Int?] = [nil, 2]
    let rows = input.flatReductions { _, value in [value] }
    XCTAssertEqual(Array(rows), [nil, 2])
  }

  func test_partialRangeVisitsBranchesOfDifferentDepths() {
    var depths: [Int] = []
    let nodes = (0...).flatReductions(1) { n, depth -> [Int] in
      depths.append(depth)
      return n < 3 ? [2 * n, 2 * n + 1] : []
    }
    XCTAssertEqual(Array(nodes), [1, 2, 4, 5, 3])
    XCTAssertEqual(depths, [0, 1, 2, 2, 1])
  }

  func test_partialRangeStartsAtLowerBoundAndStopsOnDemand() {
    var depths: [Int] = []
    let nodes = (7...).flatReductions(0) { n, depth in
      depths.append(depth)
      return [n + 1]
    }
    XCTAssertTrue(depths.isEmpty)
    XCTAssertEqual(Array(nodes.prefix(3)), [0, 1, 2])
    XCTAssertEqual(depths, [7, 8])
  }
}
