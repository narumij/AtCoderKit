@testable import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class OptimalChoicesTests: XCTestCase {
  func testDiscardedParentDoesNotKeepItsPrivateBranches() {
    var table = ChoiceTable()
    let shared = table.register([(0, ChoiceTable.terminal, 1)])
    let discarded = table.register([(1, shared, 1)])
    let kept = table.register([(2, shared, 1)])
    let root = table.register([(3, kept, 1)])
    let paths = table.paths(from: root)
    XCTAssertTrue(paths.branches(discarded, 1).isEmpty)
    XCTAssertEqual(paths.unrank(0), [3, 2, 0])
  }

  func testLaterImprovementResetsSaturatedTies() throws {
    let edges = [(0, 2), (0, 2), (0, 3), (0, 3), (0, 3)]
    let layers = [0]
    let best = try XCTUnwrap(layers.rankedOptimalChoices(0, { _, _ in edges }, through: 1, by: >))
    XCTAssertEqual(best.score, 3)
    XCTAssertEqual(best.paths.branches(best.paths.root, 5).map(\.key), [2, 3])
    XCTAssertEqual(try layers.optimalChoices(0, { _, _ in edges }, by: >)?.choices, [2])
    XCTAssertEqual(try layers.optimalChoices(0, { _, _ in edges }, at: 2, by: >)?.choices, [4])
  }

  func testSharedContinuationsKeepDistinctSuffixScores() throws {
    let best = try XCTUnwrap([0, 1].rankedOptimalChoices(0, { state, depth in
      depth == 0 ? [(1, 9), (2, 8), (3, 0)] : [(0, state), (0, 0)]
    }, by: >))
    XCTAssertEqual(best.score, 10)
    let paths = best.paths
    let branches = paths.branches(paths.root, 3)
    XCTAssertEqual(branches.map(\.key), [0, 1])
    XCTAssertEqual(Set(branches.map(\.child)).count, 1)
    XCTAssertEqual(paths.unrank(0), [0, 0])
    XCTAssertEqual(paths.unrank(1), [1, 0])
    XCTAssertNil(paths.firstRank(of: [2, 0]))
  }

  func testDistinctAcceptedStatesCanShareAnOptimalScore() throws {
    let best = try XCTUnwrap([0].rankedOptimalChoices(0, { _, _ in
      [(0, 9), (1, 5), (2, 3), (3, 5), (1, 5)]
    }, by: >, accepting: { $0 != 0 }))
    XCTAssertEqual(best.score, 5)
    for (rank, key) in [1, 3, 4].enumerated() {
      XCTAssertEqual(best.paths.unrank(rank), [key])
      XCTAssertEqual(best.paths.firstRank(of: [key]), rank)
    }
    XCTAssertNil(best.paths.firstRank(of: [0]))
    XCTAssertNil(best.paths.firstRank(of: [2]))
    XCTAssertNil(best.paths.unrank(3))
  }

  func testReusePreservesOriginalIndicesOfTies() throws {
    var visits = 0
    let best = try XCTUnwrap((0..<100).rankedOptimalChoices(0, { state, _ in
      visits += 1
      return [(state, 1), (state, 0), (state, 1)]
    }, by: >))
    XCTAssertEqual(best.score, 100)
    XCTAssertEqual(visits, 100)
    for rank in [0, 1, 123, Int.max] {
      let path = try XCTUnwrap(best.paths.unrank(rank))
      XCTAssertEqual(path.count, 100)
      XCTAssertFalse(path.contains(1))
      XCTAssertEqual(best.paths.firstRank(of: path), rank)
    }
    XCTAssertNil(best.paths.firstRank(of: Array(repeating: 1, count: 100)))
    XCTAssertEqual(visits, 100)
  }

  func testABC322ECappedSkills() throws {
    let plans = [(3, [2, 0]), (2, [0, 2]), (5, [2, 2]), (4, [1, 1])]
    for target in 1...6 {
      let goal = [target, target]
      let result = try plans.rankedOptimalChoices(
        [0, 0], { skills, plan in
          let next = zip(skills, plan.1).map { min(target, $0 + $1) }
          return [(skills, 0), (next, plan.0)]
        }, by: <, accepting: { $0 == goal })
      var best: Int?
      var choices: [[Int]] = []
      for bits in [0, 1].repeatedPermutations(ofCount: plans.count) {
        let selected = plans.indices.filter { bits[$0] == 1 }
        guard goal.indices.allSatisfy({ j in
          selected.reduce(0) { $0 + plans[$1].1[j] } >= target
        }) else { continue }
        let cost = selected.reduce(0) { $0 + plans[$1].0 }
        if cost < (best ?? Int.max) {
          best = cost
          choices.removeAll()
        }
        if cost == best { choices.append(bits) }
      }
      XCTAssertEqual(result?.score, best)
      for (rank, row) in choices.enumerated() {
        XCTAssertEqual(result?.paths.unrank(rank), row)
        XCTAssertEqual(result?.paths.firstRank(of: row), rank)
      }
      XCTAssertNil(result?.paths.unrank(choices.count))
    }
  }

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
      for bits in [0, 1].repeatedPermutations(ofCount: items.count) {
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

  func testScoresBelongToEdgesEvenWhenTheChildIsShared() throws {
    var expanded = [Int]()
    let best = try [0, 1].optimalChoices(0, { _, depth in
      expanded.append(depth)
      return AnyIterator([(0, -1), (0, 2), (0, 2)].makeIterator())
    }, at: 2, by: >)
    XCTAssertEqual(expanded, [0, 1])
    XCTAssertEqual(best?.score, 4)
    XCTAssertEqual(best?.choices, [2, 1])
  }
}
