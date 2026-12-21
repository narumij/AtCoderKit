import AlgorithmsAdvance
import XCTest

final class RankedPathBoundaryTests: XCTestCase {
  func testStopsCountingAtFirstRejectedLeaf() {
    var visited: [Int] = []
    let paths = RankedPathReductions(
      root: -1, identity: 0, combine: +,
      count: { visited.append($0); return $0 == -1 ? 1000 : 1 },
      aggregate: { $0 == -1 ? 1000 : 1 }, children: { _ in Array(0..<1000) })
    XCTAssertEqual(paths.maxRight(from: 0) { $0 == 0 }, 0)
    XCTAssertEqual(visited, [-1, 0])
    visited.removeAll()
    XCTAssertEqual(paths.minLeft(before: 1000) { $0 == 0 }, 1000)
    XCTAssertEqual(visited, [-1, 999])
  }

  func testRangeFromNearerEndPreservesOrder() {
    var visited: [Int] = []
    let paths = RankedPathReductions(
      root: -1, identity: "", combine: +,
      count: { visited.append($0); return $0 == -1 ? 10 : 1 },
      aggregate: { String($0) }, children: { _ in Array(0..<10) })
    XCTAssertEqual(paths.rangeReduction(7..<9), "78")
    XCTAssertEqual(visited, [-1, 9, 8, 7])
    visited.removeAll()
    XCTAssertEqual(paths.rangeReduction(1..<3), "12")
    XCTAssertEqual(visited, [-1, 0, 1, 2])
  }

  func testAllBoundaries() {
    for mask in 0..<32 {
      let values = (0..<32).map { ($0 & mask).nonzeroBitCount }
      let paths = RankedPathReductions(
        root: values[...], identity: 0, combine: +, count: { $0.count },
        aggregate: { $0.reduce(0, +) },
        children: { [$0.prefix($0.count / 2), $0.prefix(0), $0.dropFirst($0.count / 2)] })
      for i in 0...32 {
        for limit in 0...80 {
          var left = i
          var right = i
          var sum = 0
          while left > 0 && sum + values[left - 1] <= limit {
            left -= 1
            sum += values[left]
          }
          sum = 0
          while right < 32 && sum + values[right] <= limit {
            sum += values[right]
            right += 1
          }
          XCTAssertEqual(paths.minLeft(before: i) { $0 <= limit }, left)
          XCTAssertEqual(paths.maxRight(from: i) { $0 <= limit }, right)
        }
      }
    }
  }

  func testConcatenationOrder() {
    let tree = RankedPathReductions(
      root: Array("abcde")[...], identity: "", combine: +, count: { $0.count },
      aggregate: { String($0) }, children: { [$0.prefix(1), $0.dropFirst()] })
    XCTAssertEqual(tree.maxRight(from: 1) { "bcd".hasPrefix($0) }, 4)
    XCTAssertEqual(tree.minLeft(before: 4) { "bcd".hasSuffix($0) }, 1)
    XCTAssertNil(tree.maxRight(from: -1) { _ in true })
    XCTAssertNil(tree.minLeft(before: 6) { _ in true })
    XCTAssertNil(tree.maxRight(from: 0) { _ in false })
    XCTAssertNil(tree.minLeft(before: 5) { _ in false })
  }

  func testBothDirectionsMatchEverySubstring() {
    let text = Array("abcdefg")
    let tree = RankedPathReductions(
      root: text[...], identity: "", combine: +, count: { $0.count },
      aggregate: { String($0) },
      children: { [$0.prefix(1), $0.prefix(0), $0.dropFirst()] })
    for i in 0...text.count {
      for j in i...text.count {
        let expected = String(text[i..<j])
        XCTAssertEqual(tree.rangeReduction(i..<j), expected)
        XCTAssertEqual(tree.maxRight(from: i) { expected.hasPrefix($0) }, j)
        XCTAssertEqual(tree.minLeft(before: j) { expected.hasSuffix($0) }, i)
      }
    }
  }

  func testEachVisitedNodeIsCountedOnce() {
    var calls: [Int: Int] = [:]
    let tree = RankedPathReductions(
      root: 0, identity: "", combine: +,
      count: { node in
        calls[node, default: 0] += 1
        return [3, 1, 0, 2, 1, 1][node]
      },
      aggregate: { ["abc", "a", "", "bc", "b", "c"][$0] },
      children: { $0 == 0 ? [1, 2, 3] : [4, 5] })
    XCTAssertEqual(tree.rangeReduction(0..<2), "ab")
    XCTAssertEqual(calls.values.max(), 1)
    calls.removeAll()
    XCTAssertEqual(tree.maxRight(from: 0) { "ab".hasPrefix($0) }, 2)
    XCTAssertEqual(calls.values.max(), 1)
    calls.removeAll()
    XCTAssertEqual(tree.minLeft(before: 3) { "c".hasSuffix($0) }, 2)
    XCTAssertEqual(calls.values.max(), 1)
  }
}
