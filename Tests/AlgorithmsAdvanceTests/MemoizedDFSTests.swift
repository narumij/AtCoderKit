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

  // AGC035 D
  func test_lastCardRemovedSplitsTheInterval() throws {
    struct Interval: Hashable {
      let left, right, a, b: Int
    }

    func minimum(_ cards: [Int]) throws -> Int {
      let root = Interval(left: 0, right: cards.count - 1, a: 1, b: 1)
      let extra: Int = try memoizedDFS(root) { state in
        let weight = state.a + state.b
        return ((state.left + 1)..<state.right).flatMap { i in
          [
            Interval(left: state.left, right: i, a: state.a, b: weight),
            Interval(left: i, right: state.right, a: weight, b: state.b),
          ]
        }
      } combine: { state, costs in
        // 最後に消す i の値は両端に加わるので、係数は a + b になる。
        var best = Int.max
        for j in 0..<(costs.count / 2) {
          let value = cards[state.left + 1 + j] * (state.a + state.b)
          best = min(best, costs[2 * j] + value + costs[2 * j + 1])
        }
        return costs.isEmpty ? 0 : best
      }
      return cards[root.left] + extra + cards[root.right]
    }

    func enumerate(_ cards: [Int]) -> Int {
      guard cards.count > 2 else { return cards[0] + cards[1] }
      return (1..<(cards.count - 1)).map { i in
        var next = cards
        next[i - 1] += cards[i]
        next[i + 1] += cards[i]
        next.remove(at: i)
        return enumerate(next)
      }.min()!
    }

    XCTAssertEqual(try minimum([3, 1, 4, 2]), 16)
    XCTAssertEqual(try minimum([5, 2, 4, 1, 6, 9]), 51)
    XCTAssertEqual(try minimum([3, 1, 4, 1, 5, 9, 2, 6, 5, 3]), 115)
    for n in 2...7 {
      for mask in 0..<(1 << n) {
        let cards = (0..<n).map { (mask >> $0) & 1 }
        XCTAssertEqual(try minimum(cards), enumerate(cards), "\(cards)")
      }
    }
  }
}
