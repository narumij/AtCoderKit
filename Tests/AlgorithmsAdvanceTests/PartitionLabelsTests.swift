import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class PartitionLabelsTests: XCTestCase {
  func test_noRelabelings() {
    XCTAssertEqual(Array(partitionLabels(ofCount: 0)), [[]])
    XCTAssertEqual(Array(partitionLabels(ofCount: 3)), [
      [0, 0, 0], [0, 0, 1], [0, 1, 0], [0, 1, 1], [0, 1, 2],
    ])
    let counts = (0...6).map { n in partitionLabels(ofCount: n).reduce(0) { c, _ in c + 1 } }
    XCTAssertEqual(counts, [1, 1, 2, 5, 15, 52, 203])
  }

  // ABC390 D — 小さい例で、各組の和を XOR した値を調べる。
  func test_stoneXor() {
    let stones = [1, 2, 3]
    var values = Set<Int>()
    for labels in partitionLabels(ofCount: stones.count) {
      var sums = Array(repeating: 0, count: stones.count)
      for i in stones.indices {
        sums[labels[i]] += stones[i]
      }
      values.insert(sums.reduce(0, ^))
    }
    XCTAssertEqual(values, [0, 4, 6])
  }

  // ABC310 D — 4 人を 2 組に分ける。0 番と 1 番は同じ組にできない。
  func test_teams() {
    let teams = partitionLabels(ofCount: 4).filter { labels in
      labels.max() == 1 && labels[0] != labels[1]
    }
    XCTAssertEqual(teams.count, 4)

    // 同じ条件で、組数と相性を選択中に調べる場合。
    let pruned = (0..<4).lazy.flatSelections { (labels: [Int], _) in
      let used = (labels.max() ?? -1) + 1
      let remaining = 4 - labels.count
      if used + remaining == 2 { return [used] }
      return (0...min(used, 1)).filter { group in
        labels.count != 1 || labels[0] != group
      }
    }
    XCTAssertEqual(Array(pruned), teams)
  }

  // ABC310 D — 完成した組分けを調べる版と、各組をビット集合にして枝を切る版。
  func test_teamCountsWithConflicts() {
    for n in 1...5 {
      let labels = Array(partitionLabels(ofCount: n))
      for mask in 0..<(1 << (n * (n - 1) / 2)) {
        var bad = Array(repeating: 0, count: n)
        var k = 0
        for i in 0..<n {
          for j in 0..<i {
            if mask & (1 << k) != 0 { bad[i] |= 1 << j }
            k += 1
          }
        }
        var expected = Array(repeating: 0, count: n + 1)
        for row in labels {
          let valid = row.indices.allSatisfy { i in
            (0..<i).allSatisfy { j in row[i] != row[j] || bad[i] & (1 << j) == 0 }
          }
          if valid { expected[row.max()! + 1] += 1 }
        }
        for t in 1...n {
          let teams = (0..<n).lazy.flatReduce([Int]()) { groups, i in
            (0...groups.count).compactMap { j -> [Int]? in
              let used = max(groups.count, j + 1)
              guard used <= t, used + n - i - 1 >= t else { return nil }
              var next = groups
              if j == groups.count { next.append(0) }
              guard next[j] & bad[i] == 0 else { return nil }
              next[j] |= 1 << i
              return next
            }
          }
          XCTAssertEqual(teams.reduce(0) { c, _ in c + 1 }, expected[t])
        }
      }
    }
  }

  // ABC390 D — 一組の和が変わるたびに XOR を更新する。和が同じ組も別々に数える。
  func test_incrementalStoneXor() {
    for n in 1...6 {
      let labels = Array(partitionLabels(ofCount: n))
      for code in 0..<(0..<n).reduce(1, { x, _ in x * 3 }) {
        var digits = code
        let stones = (0..<n).map { _ in
          defer { digits /= 3 }
          return digits % 3 + 1
        }
        let expected = labels.map { row in
          var sums = Array(repeating: 0, count: n)
          for i in row.indices { sums[row[i]] += stones[i] }
          return sums.reduce(0, ^)
        }
        typealias State = (sums: [Int], xor: Int)
        let states = stones.lazy.flatReduce(State([], 0)) { state, value in
          (0...state.sums.count).map { j -> State in
            var sums = state.sums
            if j == sums.count { sums.append(0) }
            let old = sums[j]
            sums[j] += value
            return (sums, state.xor ^ old ^ sums[j])
          }
        }
        XCTAssertEqual(states.map(\.xor), expected)
      }
    }
  }

  // ARC104 E — 同じ値の位置を組に分け、組に大小順を付ける。
  func test_weakOrdersIncludeTies() {
    func orders(_ n: Int) -> [[Int]] {
      partitionLabels(ofCount: n).flatMap { labels in
        let count = (labels.max() ?? -1) + 1
        return (0..<count).permutations().map { ranks in
          labels.map { ranks[$0] }
        }
      }
    }

    for n in 1...5 {
      let expected = Set((0..<n).repeatedPermutations(ofCount: n).map { values in
        let sorted = Set(values).sorted()
        return values.map { sorted.firstIndex(of: $0)! }
      })
      let actual = orders(n)
      XCTAssertEqual(Set(actual), expected)
      XCTAssertEqual(actual.count, expected.count)
    }
    XCTAssertEqual(orders(6).count, 4683)
  }

  // ARC104 E — 同じ順位列を与える値の割り当て数を、直積の全列挙と照合する。
  func testWeakOrderWeights() {
    func weight(_ ranks: [Int], _ limits: [Int]) -> Int {
      let count = ranks.max()! + 1
      var bounds = Array(repeating: Int.max, count: count)
      for (rank, limit) in zip(ranks, limits) {
        bounds[rank] = min(bounds[rank], limit)
      }
      var ways = [1] + Array(repeating: 0, count: count)
      var start = 0
      for end in Set(bounds).sorted() {
        let width = end - start
        var next = ways
        for i in 0..<count where ways[i] > 0 {
          var choose = 1
          for j in i..<count {
            let n = j - i + 1
            if bounds[j] < end || n > width { break }
            choose = choose * (width - n + 1) / n
            next[j + 1] += ways[i] * choose
          }
        }
        ways = next
        start = end
      }
      return ways[count]
    }

    for limits in [[1], [2, 2], [1, 3, 2], [4, 2, 4, 3], [6, 6, 6, 6, 6, 6]] {
      var expected: [[Int]: Int] = [:]
      for values in limits.map({ 1...$0 }).cartesianProduct() {
        let sorted = Set(values).sorted()
        let ranks = values.map { sorted.firstIndex(of: $0)! }
        expected[ranks, default: 0] += 1
      }
      for labels in partitionLabels(ofCount: limits.count) {
        for order in (0...labels.max()!).permutations() {
          let ranks = labels.map { order[$0] }
          XCTAssertEqual(weight(ranks, limits), expected.removeValue(forKey: ranks) ?? 0)
        }
      }
      XCTAssertTrue(expected.isEmpty)
    }
  }

  func testOrderMatchesPrefixDefinition() {
    for n in 0...7 {
      var rows = [[Int]()]
      for _ in 0..<n {
        rows = rows.flatMap { prefix in
          (0...((prefix.max() ?? -1) + 1)).map { prefix + [$0] }
        }
      }
      XCTAssertEqual(Array(partitionLabels(ofCount: n)), rows)
    }
    XCTAssertEqual(partitionLabels(ofCount: 2048).first(where: { _ in true }), Array(repeating: 0, count: 2048))
  }
}
