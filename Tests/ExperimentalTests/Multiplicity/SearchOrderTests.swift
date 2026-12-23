import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

// ARC017 C。品物は正の重さを持ち、同じ重さでも入力位置で区別する。
// 解のビット i は入力位置 i の採否。順位は指定した位置順で、見送りを先に数える。
final class SearchOrderTests: XCTestCase {
  private enum Search: CaseIterable {
    case input, heaviest, closestToRemaining
  }

  private struct State: Hashable {
    let available: Int
    let remaining: Int
  }

  private struct Packing {
    let weights: [Int]
    let target: Int
    let search: Search
    private var memo: [State: Int] = [:]
    private var all: Int { (1 << weights.count) - 1 }
    var states: Int { memo.count }

    init(_ weights: [Int], target: Int, search: Search) {
      self.weights = weights
      self.target = target
      self.search = search
    }

    mutating func count() -> Int {
      count(all, target)
    }

    private mutating func count(_ available: Int, _ remaining: Int) -> Int {
      if remaining == 0 { return 1 }
      if available == 0 || remaining < 0 { return 0 }
      let key = State(available: available, remaining: remaining)
      if let cached = memo[key] { return cached }
      let candidates = weights.indices.filter { available & (1 << $0) != 0 }
      let i: Int
      switch search {
      case .input:
        i = candidates[0]
      case .heaviest:
        i = candidates.min { weights[$0] > weights[$1] }!
      case .closestToRemaining:
        i = candidates.min { abs(remaining - weights[$0]) < abs(remaining - weights[$1]) }!
      }
      let rest = available ^ (1 << i)
      let skip = count(rest, remaining)
      let take = count(rest, remaining - weights[i])
      memo[key] = skip + take
      return skip + take
    }

    // order は入力位置の順列。件数を求める再帰の順序はここには現れない。
    mutating func solution(at rank: Int, order: [Int]) -> Int? {
      guard rank >= 0, rank < count() else { return nil }
      var offset = rank, mask = 0, available = all, remaining = target
      for i in order {
        available ^= 1 << i
        let skip = count(available, remaining)
        if offset >= skip {
          offset -= skip
          mask |= 1 << i
          remaining -= weights[i]
        }
      }
      return mask
    }

    mutating func rank(of mask: Int, order: [Int]) -> Int? {
      guard (0...all).contains(mask) else { return nil }
      var rank = 0, available = all, remaining = target
      for i in order {
        available ^= 1 << i
        if mask & (1 << i) != 0 {
          rank += count(available, remaining)
          remaining -= weights[i]
        }
      }
      return remaining == 0 ? rank : nil
    }
  }

  // 全部の品物で一度だけ数える。目標を超えた和は使わない。
  private struct SumTable {
    let weights: [Int]
    let target: Int
    let counts: [Int]

    init(_ weights: [Int], target: Int) {
      self.weights = weights
      self.target = target
      var ways = [1] + Array(repeating: 0, count: target)
      for w in weights where w <= target {
        for s in (w...target).reversed() { ways[s] += ways[s - w] }
      }
      counts = ways
    }

    // 全体[s] = 除外後[s] + 除外後[s-w]。小さい和から引けば上書きできる。
    private func remove(_ w: Int, from ways: inout [Int], through limit: Int) {
      guard w <= limit else { return }
      for s in w...limit { ways[s] -= ways[s - w] }
    }

    func solution(at rank: Int, order: [Int]) -> Int? {
      guard rank >= 0, rank < counts[target] else { return nil }
      var ways = counts, offset = rank, mask = 0, remaining = target
      for i in order {
        remove(weights[i], from: &ways, through: remaining)
        if offset >= ways[remaining] {
          offset -= ways[remaining]
          mask |= 1 << i
          remaining -= weights[i]
        }
      }
      return mask
    }

    func rank(of mask: Int, order: [Int]) -> Int? {
      guard mask >= 0, mask < (1 << weights.count) else { return nil }
      var ways = counts, result = 0, remaining = target
      for i in order {
        remove(weights[i], from: &ways, through: remaining)
        if mask & (1 << i) != 0 {
          result += ways[remaining]
          remaining -= weights[i]
          if remaining < 0 { return nil }
        }
      }
      return remaining == 0 ? result : nil
    }
  }

  func testAllOutputOrders() {
    // 出力順の先頭が最上位の選択。重さや目標値に依存しない。
    let orders = (0..<4).permutations().map { order in
      (order, order.map { [0, 1 << $0] }.reduceProduct(0, |))
    }
    for weights in (1...2).repeatedPermutations(ofCount: 4) {
      let sums = weights.reduceSubsets(0, +)
      let masksBySum = sums.indices.grouped { sums[$0] }
      for target in 1...9 {
        let answers = masksBySum[target, default: []]
        let table = SumTable(weights, target: target)
        XCTAssertEqual(table.counts[target], answers.count)
        var searches = Search.allCases.map { Packing(weights, target: target, search: $0) }
        for i in searches.indices { XCTAssertEqual(searches[i].count(), answers.count) }
        for (order, masks) in orders {
          let sorted = masks.filter { sums[$0] == target }
          XCTAssertEqual(sorted.count, answers.count)
          for rank in -1...sorted.count {
            let expected = sorted.indices.contains(rank) ? sorted[rank] : nil
            XCTAssertEqual(table.solution(at: rank, order: order), expected)
            for i in searches.indices {
              XCTAssertEqual(searches[i].solution(at: rank, order: order), expected)
            }
          }
          for mask in -1...sums.count {
            let expected = sorted.firstIndex(of: mask)
            XCTAssertEqual(table.rank(of: mask, order: order), expected)
            for i in searches.indices {
              XCTAssertEqual(searches[i].rank(of: mask, order: order), expected)
            }
          }
        }
      }
    }
  }

  // 同じ辞書を使い続けても、出力順を変えると未計算の部分問題が増える。
  func testMemoReuse() {
    let weights = Array(1...8)
    func sizes(_ search: Search, order: [Int]) -> [Int] {
      var packing = Packing(weights, target: 18, search: search)
      let count = packing.count()
      XCTAssertEqual(count, 14)
      let before = packing.states
      for rank in 0..<count {
        XCTAssertNotNil(packing.solution(at: rank, order: order))
      }
      return [before, packing.states]
    }
    let input = Array(weights.indices)
    XCTAssertEqual(sizes(.input, order: input), [77, 77])
    XCTAssertEqual(sizes(.heaviest, order: input), [72, 342])
    XCTAssertEqual(sizes(.heaviest, order: input.reversed()), [72, 72])
    XCTAssertEqual(sizes(.closestToRemaining, order: input), [87, 346])
  }
}
