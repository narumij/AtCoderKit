import AlgorithmsExtra
import XCTest

final class RangeSubsetTests: XCTestCase {
  // Disjoint Sparse Table の分割を使う。表同士の積を作らず、品物を一つずつ追加する。
  private struct Table {
    let weights: [Int]
    let limit: Int
    let rows: [[[Int]]]

    init(_ weights: [Int], limit: Int) {
      self.weights = weights
      self.limit = limit
      var rows: [[[Int]]] = []
      var half = 1
      while half < weights.count {
        var row = Array(repeating: [Int](), count: weights.count)
        for mid in stride(from: half, to: weights.count, by: 2 * half) {
          func build(_ indices: some Sequence<Int>) {
            var dp = [1] + Array(repeating: 0, count: limit)
            for i in indices {
              let w = weights[i]
              for s in stride(from: limit, through: w, by: -1) {
                dp[s] += dp[s - w]
              }
              row[i] = dp
            }
          }
          build((mid - half..<mid).reversed())
          build(mid..<min(mid + half, weights.count))
        }
        rows.append(row)
        half *= 2
      }
      self.rows = rows
    }

    func count(in range: Range<Int>, sum: Int) -> Int {
      precondition((0...limit).contains(sum))
      let l = range.lowerBound, r = range.upperBound - 1
      if range.isEmpty { return sum == 0 ? 1 : 0 }
      if l == r { return (sum == 0 ? 1 : 0) + (weights[l] == sum ? 1 : 0) }
      let k = Int.bitWidth - 1 - (l ^ r).leadingZeroBitCount
      let left = rows[k][l], right = rows[k][r]
      return (0...sum).reduce(0) { $0 + left[$1] * right[sum - $1] }
    }
  }

  func testEveryRangeIncludingEmptyAndTruncatedBlocks() {
    let weights = [0, 2, 2, 5, 1, 12, 0, 3, 4, 1, 2]
    let limit = 9
    let tables = (0...weights.count).map { Table(Array(weights.prefix($0)), limit: limit) }
    // 同じ区間を含む全ての表に対して、部分集合の列挙は一度で済む。
    for r in 0...weights.count {
      for l in 0...r {
        var expected = Array(repeating: 0, count: limit + 1)
        for sum in weights[l..<r].reduceSubsets(0, +) where sum <= limit {
          expected[sum] += 1
        }
        for n in r...weights.count {
          for s in 0...limit {
            XCTAssertEqual(tables[n].count(in: l..<r, sum: s), expected[s], "n=\(n), range=\(l)..<\(r), sum=\(s)")
          }
        }
      }
    }
  }

  // 隣の二区間で一つの和だけを求めてしまうと、第三区間へはつなげられない。
  func testOneCoefficientCannotReplaceTheWholeTable() {
    let a = Table([2, 4, 3], limit: 5)
    let b = Table([1, 6, 3], limit: 5)
    XCTAssertEqual(a.count(in: 0..<2, sum: 5), b.count(in: 0..<2, sum: 5))
    XCTAssertEqual(a.count(in: 0..<3, sum: 5), 1)
    XCTAssertEqual(b.count(in: 0..<3, sum: 5), 0)
  }
}
