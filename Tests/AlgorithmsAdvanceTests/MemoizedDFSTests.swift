import AlgorithmsAdvance
import Algorithms
import XCTest

private func countOrders(_ prerequisites: [Int]) throws -> Int {
  let goal = (1 << prerequisites.count) - 1
  return try memoizedDFS(0) { mask in
    prerequisites.indices.compactMap { i in
      let bit = 1 << i
      let required = prerequisites[i]
      guard mask & bit == 0, mask & required == required else { return nil }
      return mask | bit
    }
  } combine: { mask, counts in
    mask == goal ? 1 : counts.reduce(0, +)
  }
}

final class MemoizedDFSTests: XCTestCase {
  func test_sharedChildIsComputedOnceButBothPathsCount() throws {
    let edges = [[1, 2], [3], [3], []]
    var expanded = [Int]()
    var computed = [Int]()
    let result: Int = try memoizedDFS(0) { v in
      expanded.append(v)
      return edges[v]
    } combine: { v, counts in
      computed.append(v)
      return v == 3 ? 1 : counts.reduce(0, +)
    }
    XCTAssertEqual(result, 2)
    XCTAssertEqual(expanded, [0, 1, 3, 2])
    XCTAssertEqual(computed, [3, 1, 2, 0])
  }

  func test_preservesOrderAndParallelEdges() throws {
    let edges = ["root": ["b", "a", "b"]]
    let result: String = try memoizedDFS("root") { edges[$0] ?? [] } combine: { v, parts in
      parts.isEmpty ? v : parts.joined()
    }
    XCTAssertEqual(result, "bab")
  }

  func test_cachedNilIsAResult() throws {
    var calls = 0
    let result: Int? = try memoizedDFS(0) { $0 == 0 ? [1, 1] : [] } combine: { v, values in
      calls += 1
      if v == 0 { XCTAssertEqual(values, [nil, nil]) }
      return nil
    }
    XCTAssertNil(result)
    XCTAssertEqual(calls, 2)
  }

  func test_cycleOnActivePath() {
    XCTAssertThrowsError(try memoizedDFS(0, children: { [1 - $0] }, combine: { _, _ in 0 })) {
      XCTAssertEqual($0 as? MemoizedDFSError, .cycle)
    }
  }

  func test_deepPath() throws {
    let result: Int = try memoizedDFS(0) { $0 < 10_000 ? [$0 + 1] : [] } combine: { _, values in
      (values.first ?? 0) + 1
    }
    XCTAssertEqual(result, 10_001)
  }

  // ABC041 D — ビット集合が同じなら、そこまでの着順にかかわらず残りの選択肢は同じ。
  func test_countOrders() throws {
    XCTAssertEqual(try countOrders([]), 1)
    XCTAssertEqual(try countOrders([0, 0, 1]), 3)
    XCTAssertEqual(try countOrders([2, 1]), 0)
    XCTAssertEqual(try countOrders(Array(repeating: 0, count: 10)), 3_628_800)
  }

  func test_matchesPermutationsForAllFourRunnerConstraints() throws {
    let orders = (0..<4).permutations()
    for bits in 0..<(1 << 12) {
      var required = [Int](repeating: 0, count: 4)
      var k = 0
      for i in 0..<4 {
        for j in 0..<4 where i != j {
          if bits & (1 << k) != 0 { required[i] |= 1 << j }
          k += 1
        }
      }
      let expected = orders.filter { order in
        var seen = 0
        for v in order {
          guard seen & required[v] == required[v] else { return false }
          seen |= 1 << v
        }
        return true
      }.count
      XCTAssertEqual(try countOrders(required), expected, "constraints: \\(bits)")
    }
  }
}
