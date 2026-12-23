import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class LayerReductionsTests: XCTestCase {
  func testFlatReduceAtEveryDepth() {
    func step(_ value: Int, _ x: Int) -> [Int] {
      value == 3 ? [] : [value, (value + x) % 4, value]
    }
    for n in 0...5 {
      for input in [0, 1, 3].repeatedPermutations(ofCount: n) {
        let layers = Array(input.flatReduceLayers(0, step))
        XCTAssertEqual(layers.count, n + 1)
        for (i, layer) in layers.enumerated() {
          XCTAssertEqual(layer, Array(input.prefix(i).lazy.flatReduce(0, step)))
        }
        let histograms = layers.map { Dictionary(grouping: $0, by: { $0 }).mapValues(\.count) }
        let counted = Array(input.countedLayers(0, unit: 1, step))
        XCTAssertEqual(histograms, counted)
        XCTAssertEqual(counted, Array(input.frontierReductions(0, unit: 1, step)))
      }
    }
  }

  func testSubsetAtEveryPrefix() {
    for n in 0...6 {
      for input in [0, 1, 2].repeatedPermutations(ofCount: n) {
        let final = input.reduceSubsets(0) { 10 * $0 + $1 }
        let layers = Array(input.subsetReductions(0) { 10 * $0 + $1 })
        XCTAssertEqual(layers.count, n + 1)
        for (i, layer) in layers.enumerated() {
          XCTAssertEqual(layer, Array(final.prefix(1 << i)))
          XCTAssertEqual(layer, input.prefix(i).reduceSubsets(0) { 10 * $0 + $1 })
        }
      }
    }
  }

  func testSubsetOrderDiffersFromParentOrder() {
    let input = [1, 2]
    let parents = input.flatReduceLayers(0) { s, x in [s, s + x] }
    XCTAssertEqual(Array(parents), [[0], [0, 1], [0, 2, 1, 3]])
    XCTAssertEqual(Array(input.subsetReductions(0, +)), [[0], [0, 1], [0, 1, 2, 3]])
  }

  func testOneChoiceMatchesReductions() {
    let input = [2, 5, 7]
    let layers = input.flatReduceLayers(0) { s, x in CollectionOfOne(s + x) }
    XCTAssertEqual(Array(layers), input.reductions(0, +).map { [$0] })
  }

  func testLookaheadWithInitialValue() {
    var calls = 0
    let input = [1, 2, 3]
    var cursor = input.lazy.reductions(0) { s, x in
      calls += 1
      return s + x
    }.makeIterator()
    XCTAssertEqual(cursor.next(), 0)
    XCTAssertEqual(calls, 1)
  }

  func testRevisitingDiffersFromShortestDistance() {
    let graph = [[1, 1], [0]]
    let walks = (0..<2).countedLayers(0, unit: 1) { v, _ in graph[v] }
    XCTAssertEqual(Array(walks), [[0: 1], [1: 2], [0: 2]])
    let shortest = breadthFirstLayers(from: [0: 1], combining: +) { current, emit in
      for (v, count) in current {
        for w in graph[v] { emit(w, count) }
      }
    }
    XCTAssertEqual(shortest[0]?.distance, 0)
    XCTAssertEqual(shortest[0]?.value, 1)
    XCTAssertEqual(shortest[1]?.value, 2)
  }

  func testMergeBeforeExpansion() {
    var calls = 0
    let layers = (0..<60).countedLayers(0, unit: 1) { s, _ in
      calls += 1
      return [s, s + 1]
    }
    let last = layers.reduce([:]) { _, layer in layer }
    XCTAssertEqual(last.count, 61)
    XCTAssertEqual(last.values.reduce(0, +), 1 << 60)
    XCTAssertEqual(calls, 1830)
  }
}
