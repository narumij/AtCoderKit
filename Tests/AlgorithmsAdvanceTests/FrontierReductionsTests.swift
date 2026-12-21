import AlgorithmsAdvance
import Algorithms
import AlgorithmsExtra
import XCTest

final class FrontierReductionsTests: XCTestCase {
  func testMatchesEveryPrefixOfFlatReduce() {
    let input = [0, 2, 1, 2, 0, 3]
    func step(_ x: Int, _ weight: Int) -> [Int] {
      x == 3 ? [] : [x, (x + weight) % 4, x]
    }
    let layers = Array(input.frontierReductions(0, unit: 1, step))
    let reference = input.lazy.reductions([0: 1]) { layer, weight in
      var next: [Int: Int] = [:]
      for (v, count) in layer {
        for w in step(v, weight) { next[w, default: 0] += count }
      }
      return next
    }
    XCTAssertEqual(layers, Array(reference))
    XCTAssertEqual(layers.count, input.count + 1)
    for (i, layer) in layers.enumerated() {
      let expected = input.prefix(i).lazy.flatReduce(0, step).reduce(into: [Int: Int]()) {
        $0[$1, default: 0] += 1
      }
      XCTAssertEqual(layer, expected)
    }
  }

  func testRevisitsAreRequiredForExactLength() {
    let graph = [[1, 2], [0], [0]]
    let layers = (0..<4).frontierReductions(0, unit: 1) { v, _ in graph[v] }
    XCTAssertEqual(Array(layers), [[0: 1], [1: 1, 2: 1], [0: 2], [1: 2, 2: 2], [0: 4]])
    XCTAssertEqual(breadthFirst(from: [0]) { graph[$0] }.map(\.vertex), [0, 1, 2])
  }

  func testLazyAndReplayable() {
    var calls = 0
    let layers = (0..<60).frontierReductions(0, unit: 1) { size, _ in
      calls += 1
      return [size, size + 1]
    }
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(layers.prefix(2)), [[0: 1], [0: 1, 1: 1]])
    XCTAssertEqual(calls, 1)
    calls = 0
    let last = layers.reduce([:]) { _, layer in layer }
    XCTAssertEqual(last.count, 61)
    XCTAssertEqual(last.values.reduce(0, +), 1 << 60)
    XCTAssertEqual(calls, 1830)
  }

  func testDeadEnds() {
    let empty = [Int]().frontierReductions(0, unit: 1) { _, _ in [Int]() }
    XCTAssertEqual(Array(empty), [[0: 1]])
    let dead = [1, 2].frontierReductions(0, unit: 1) { _, _ in [Int]() }
    XCTAssertEqual(Array(dead), [[0: 1], [:], [:]])
  }
}
