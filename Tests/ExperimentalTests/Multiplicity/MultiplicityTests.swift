import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class MultiplicityTests: XCTestCase {
  private func ranks(_ values: [Int]) -> [Int] {
    let sorted = Set(values).sorted()
    return values.map { sorted.firstIndex(of: $0)! }
  }

  private func lis(_ values: [Int]) -> Int {
    var lengths = Array(repeating: 1, count: values.count)
    for i in values.indices {
      for j in 0..<i where values[j] < values[i] {
        lengths[i] = max(lengths[i], lengths[j] + 1)
      }
    }
    return lengths.max() ?? 0
  }

  func testARC104E() {
    for n in 1...4 {
      for limits in (1...3).repeatedPermutations(ofCount: n) {
        var expected: [[Int]: Int] = [:]
        var total = 0
        for values in limits.map({ 1...$0 }).cartesianProduct() {
          expected[ranks(values), default: 0] += 1
          total += lis(values)
        }
        var weightedTotal = 0
        for entry in weightedOrders(limits: limits) {
          XCTAssertEqual(expected.removeValue(forKey: entry.representative), entry.multiplicity)
          weightedTotal += lis(entry.representative) * entry.multiplicity
        }
        XCTAssertTrue(expected.isEmpty)
        XCTAssertEqual(weightedTotal, total)
      }
    }
  }

  func testLargeValueRange() {
    let orders = Array(weightedOrders(limits: [1_000_000, 1_000_000]))
    XCTAssertEqual(orders.count, 3)
    XCTAssertEqual(orders.reduce(0) { $0 + $1.multiplicity }, 1_000_000_000_000)
  }

  private func score(_ cards: [Int]) -> Int {
    var points = Array(0...9)
    for card in cards { points[card] *= 10 }
    return points.reduce(0, +)
  }

  func testABC193D() {
    let first = [1, 2, 3, 4]
    let second = [5, 6, 7, 8]
    func wins(_ draw: [Int]) -> Bool {
      score(first + [draw[0]]) > score(second + [draw[1]])
    }

    for copies in 2...4 {
      var deck = (1...9).flatMap { Array(repeating: $0, count: copies) }
      for card in first + second { deck.remove(at: deck.firstIndex(of: card)!) }
      var expected: [[Int]: Int] = [:]
      var victories = 0
      for i in deck.indices {
        for j in deck.indices where i != j {
          let draw = [deck[i], deck[j]]
          expected[draw, default: 0] += 1
          if wins(draw) { victories += 1 }
        }
      }
      let counts = Dictionary(grouping: deck, by: { $0 }).mapValues { $0.count }
      var weightedWins = 0
      for entry in orderedDraws(remaining: counts) {
        XCTAssertEqual(expected.removeValue(forKey: entry.representative), entry.multiplicity)
        if wins(entry.representative) { weightedWins += entry.multiplicity }
      }
      XCTAssertTrue(expected.isEmpty)
      XCTAssertEqual(weightedWins, victories)
    }

    // 順位列が同じでも、手札と同じ数字を引いたかで勝敗が変わる。
    XCTAssertEqual(ranks([4, 9]), ranks([4, 8]))
    XCTAssertTrue(wins([4, 9]))
    XCTAssertFalse(wins([4, 8]))
  }
}
