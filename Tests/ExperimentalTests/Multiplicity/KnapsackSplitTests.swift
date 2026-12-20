import Algorithms
import XCTest

final class KnapsackSplitTests: XCTestCase {
  private struct Item {
    let weight: Int
    let value: Int
  }

  // 正の重さの0/1ナップサック。全容量での選択履歴は保存しない。
  private func best(_ items: ArraySlice<Item>, capacity: Int) -> [Int] {
    var dp = Array(repeating: 0, count: capacity + 1)
    for item in items {
      for c in stride(from: capacity, through: item.weight, by: -1) {
        dp[c] = max(dp[c], dp[c - item.weight] + item.value)
      }
    }
    return dp
  }

  // 再帰に入る前に両表を手放せるよう、分割点だけを返す。
  private func split(_ left: ArraySlice<Item>, _ right: ArraySlice<Item>, capacity: Int) -> Int {
    let a = best(left, capacity: capacity)
    let b = best(right, capacity: capacity)
    var cut = 0
    for c in 1...capacity where a[c] + b[capacity - c] > a[cut] + b[capacity - cut] {
      cut = c
    }
    return cut
  }

  private func recover(_ items: ArraySlice<Item>, capacity: Int, into chosen: inout [Int]) {
    guard capacity > 0, !items.isEmpty else { return }
    if items.count == 1 {
      let item = items[items.startIndex]
      if item.weight <= capacity && item.value > 0 { chosen.append(items.startIndex) }
      return
    }
    let mid = items.startIndex + items.count / 2
    let left = items[..<mid], right = items[mid...]
    let c = split(left, right, capacity: capacity)
    recover(left, capacity: c, into: &chosen)
    recover(right, capacity: capacity - c, into: &chosen)
  }

  func testOptimalWitnessForEverySubrange() {
    let items = [
      Item(weight: 2, value: 3), Item(weight: 1, value: 2), Item(weight: 2, value: 3),
      Item(weight: 4, value: 6), Item(weight: 1, value: -1), Item(weight: 5, value: 7),
      Item(weight: 1, value: 0), Item(weight: 3, value: 5),
    ]
    for l in 0...items.count {
      for r in l...items.count {
        let slice = items[l..<r]
        for capacity in 0...12 {
          var expected = 0
          for subset in slice.combinations(ofCount: 0...) {
            if subset.reduce(0, { $0 + $1.weight }) <= capacity {
              expected = max(expected, subset.reduce(0) { $0 + $1.value })
            }
          }
          var chosen: [Int] = []
          recover(slice, capacity: capacity, into: &chosen)
          XCTAssertEqual(chosen, Set(chosen).sorted())
          XCTAssertTrue(chosen.allSatisfy { slice.indices.contains($0) })
          XCTAssertLessThanOrEqual(chosen.reduce(0) { $0 + items[$1].weight }, capacity)
          XCTAssertEqual(chosen.reduce(0) { $0 + items[$1].value }, expected)
        }
      }
    }
  }

  func testSlackDuplicatesTheSameSelection() {
    let items = [Item(weight: 1, value: 2), Item(weight: 1, value: 3)]
    let left = best(items.prefix(1), capacity: 3)
    let right = best(items.suffix(1), capacity: 3)
    let scores = zip(left, right.reversed()).map(+)
    XCTAssertEqual(scores, [3, 5, 5, 2])
    // 余った容量をどちらに配っても、最適な品物の組は一つ。
    var chosen: [Int] = []
    recover(items[...], capacity: 3, into: &chosen)
    XCTAssertEqual(chosen, [0, 1])
  }
}
