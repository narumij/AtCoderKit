import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SelectionBoundaryTests: XCTestCase {
  // ABC310 D。各組に今後入れない人だけを残す。空マスクの組も消さない。
  private func moves(_ masks: [Int], _ person: (Int, Int)) -> [(state: [Int], label: Int)] {
    let (i, incompatible) = person
    let future = ~((1 << (i + 1)) - 1)
    return (0...masks.count).compactMap { group in
      if group < masks.count && masks[group] & (1 << i) != 0 { return nil }
      var next = masks.map { $0 & future }
      if group == masks.count { next.append(0) }
      next[group] |= incompatible & future
      return (next, group)
    }
  }

  func testAllConflictGraphsOnFivePeople() {
    let n = 5
    let pairs = (0..<n).flatMap { i in (0..<i).map { j in (j, i) } }
    let rows = Array(partitionLabels(ofCount: n))
    for bits in 0..<(1 << pairs.count) {
      let conflicts = pairs.indices.compactMap { bits & (1 << $0) == 0 ? nil : pairs[$0] }
      var forbidden = [Int](repeating: 0, count: n)
      for (a, b) in conflicts { forbidden[a] |= 1 << b }
      let input = Array(forbidden.enumerated()).map { ($0.offset, $0.element) }
      let expected = rows.filter { labels in conflicts.allSatisfy { labels[$0.0] != labels[$0.1] } }
      let actual = input.flatTransduce([Int]()) { masks, person in
        self.moves(masks, person).map { ($0.state, $0.label) }
      }
      XCTAssertEqual(actual.map { $0.outputs }, expected)
      let counts = Array(input.frontierReductions([Int](), unit: 1) { masks, person in
        self.moves(masks, person).map { $0.state }
      }).last!
      let totals = Dictionary(uniqueKeysWithValues: counts.map { ($0.key.count, $0.value) })
      XCTAssertEqual(totals, Dictionary(grouping: expected) { $0.max()! + 1 }.mapValues { $0.count })
    }
  }

  func testGroupCountAloneIsInsufficient() {
    // 人 1 と 3 が同じ組になれない。人 1 の所属先で次の候補が変わる。
    let bit = 1 << 3
    let a = [0, 0, 1]
    let b = [0, 1, 0]
    let input = [(0, 0), (1, bit), (2, 0), (3, 0)]
    func options(_ prefix: [Int]) -> [Int] {
      let masks = zip(input, prefix).reduce([Int]()) { state, item in
        moves(state, item.0).first { $0.label == item.1 }!.state
      }
      return moves(masks, input[3]).map { $0.label }
    }
    XCTAssertEqual(options(a), [1, 2])
    XCTAssertEqual(options(b), [0, 2])
  }

  func testLocalBranchIndexNeedsDecoding() throws {
    let input = [(0, 1 << 1), (1, 0), (2, 0)]
    let keys = try XCTUnwrap(input.flatReduceChoices([Int](), { state, person in
      self.moves(state, person).map { $0.state }
    }, at: 0, accepting: { $0.count == 2 }))
    let decoded = zip(input, keys).transduce([Int]()) { state, item in
      let move = moves(state, item.0)[item.1]
      state = move.state
      return move.label
    }
    XCTAssertEqual(keys, [0, 0, 0])
    XCTAssertEqual(decoded.outputs, [0, 1, 0])
  }
}
