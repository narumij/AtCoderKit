import AlgorithmsAdvance
import XCTest

final class OptimalChoicesTests: XCTestCase {
  func testKnapsack() throws {
    let items = [(2, 3), (3, 4), (5, 7)]
    func step(_ room: Int, _ item: (Int, Int)) -> [(Int, Int)] {
      let (weight, value) = item
      return weight <= room ? [(room, 0), (room - weight, value)] : [(room, 0)]
    }
    let first = try XCTUnwrap(items.optimalChoices(5, step, by: >))
    XCTAssertEqual(first.score, 7)
    XCTAssertEqual(first.choices, [0, 0, 1])
    let second = try XCTUnwrap(items.optimalChoices(5, step, at: 1, by: >))
    XCTAssertEqual(second.score, 7)
    XCTAssertEqual(second.choices, [1, 1, 0])
    XCTAssertNil(try items.optimalChoices(5, step, at: 2, by: >))
  }

  func testMinimumCostToDestination() throws {
    let layers = [
      [[(1, 9), (1, 3), (2, 1)]],
      [[], [(0, -9), (1, -2)], [(1, 0), (1, 4)]],
    ]
    for (rank, expected) in [[1, 1], [2, 0]].enumerated() {
      let path = try XCTUnwrap(layers.optimalChoices(
        0, { $1[$0] }, at: rank, by: <, accepting: { $0 == 1 }))
      XCTAssertEqual(path.score, 1)
      XCTAssertEqual(path.choices, expected)
    }
    XCTAssertNil(try layers.optimalChoices(0, { $1[$0] }, by: <, accepting: { $0 == 2 }))
  }

  func testAllSmallSubsets() throws {
    let items = [(0, 0), (1, -2), (2, 2), (2, 2), (1, 0), (3, 4)]
    for capacity in 0...9 {
      var scores: [(Int, [Int])] = []
      for mask in 0..<(1 << items.count) {
        let bits = items.indices.reversed().map { (mask >> $0) & 1 }
        var weight = 0
        var score = 0
        for (item, bit) in zip(items, bits) where bit == 1 {
          weight += item.0
          score += item.1
        }
        if weight == capacity { scores.append((score, bits)) }
      }
      for better: (Int, Int) -> Bool in [{ $0 < $1 }, { $0 > $1 }] {
        let best = scores.map { $0.0 }.min(by: better)
        let expected = scores.filter { $0.0 == best }
        for rank in 0...expected.count {
          let result = try items.optimalChoices(capacity, { room, item in
            room >= item.0 ? [(room, 0), (room - item.0, item.1)] : [(room, 0)]
          }, at: rank, by: better, accepting: { $0 == 0 })
          if rank == expected.count {
            XCTAssertNil(result)
          } else {
            XCTAssertEqual(result?.score, best)
            XCTAssertEqual(result?.choices, expected[rank].1)
          }
        }
      }
    }
  }

  func testEmptyDeadEndAndCappedTies() throws {
    func step(_ x: Int, _: Int) -> [(Int, Int)] { [(x, 0), (x, 0)] }
    XCTAssertEqual(try [Int]().optimalChoices(0, step, by: >)?.choices, [])
    XCTAssertNil(try [1].optimalChoices(0, step, at: -1, by: >))
    XCTAssertNil(try [1].optimalChoices(0, { _, _ in [(Int, Int)]() }, by: >))
    let result = try (0..<100).optimalChoices(0, step, at: Int.max, by: >)
    let ones = Int.bitWidth - 1
    XCTAssertEqual(result?.choices, Array(repeating: 0, count: 100 - ones) + Array(repeating: 1, count: ones))
  }
}
