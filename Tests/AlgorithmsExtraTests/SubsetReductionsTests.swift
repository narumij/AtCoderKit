import AtCoderKit
import XCTest

final class SubsetReductionsTests: XCTestCase {

  func test_maskSelectsElementsInInputOrder() {
    let words = "abc".subsetReductions("") { $0 + String($1) }
    XCTAssertEqual(words, ["", "a", "b", "ab", "c", "ac", "bc", "abc"])
    XCTAssertEqual(words[0b101], "ac")
  }

  func test_emptySubsetKeepsInitialValue() {
    XCTAssertEqual([Int]().subsetReductions(1, *), [1])
    XCTAssertEqual([2, 2].subsetReductions(1, *), [1, 2, 2, 4])
  }

  func test_oneOperationPerNonemptySubset() {
    var calls = 0
    let sums = (1...8).subsetReductions(0) { sum, x in
      calls += 1
      return sum + x
    }
    XCTAssertEqual(sums.count, 256)
    XCTAssertEqual(calls, 255)
  }

  // ABC374 C
  func test_minimizeLongerShift() {
    let times = [3, 7, 2, 5]
    let total = times.reduce(0, +)
    #if true
    let best = times.subsetReductions(0, +).map { max($0, total - $0) }.min()
    #elseif true
    var best = total
    for group in times.combinations(ofCount: 0...) {
      let x = group.reduce(0, +)
      best = min(best, max(x, total - x))
    }
    #else
    var best = total
    for mask in 0..<(1 << times.count) {
      var x = 0
      for i in 0..<times.count {
        if mask & (1 << i) != 0 {
          x += times[i]
        }
      }
      best = min(best, max(x, total - x))
    }
    #endif
    XCTAssertEqual(best, 9)
  }

  // 鉄則 B14
  func test_meetInTheMiddle() {
    let a = [3, 8, 5, 2]
    #if true
    let left = a.prefix(2).subsetReductions(0, +)
    let right = Set(a.dropFirst(2).subsetReductions(0, +))
    XCTAssertTrue(left.contains { right.contains(13 - $0) })
    XCTAssertFalse(left.contains { right.contains(12 - $0) })
    #elseif true
    func sums(_ half: ArraySlice<Int>) -> [Int] {
      half.combinations(ofCount: 0...).map { $0.reduce(0, +) }
    }
    let left = sums(a.prefix(a.count / 2))
    let right = sums(a.dropFirst(a.count / 2)).sorted()
    func found(_ k: Int) -> Bool {
      left.contains { x in
        let i = right.partitioningIndex { $0 >= k - x }
        return i < right.endIndex && right[i] == k - x
      }
    }
    XCTAssertTrue(found(13))
    XCTAssertFalse(found(12))
    #else
    func sums(_ start: Int, _ n: Int) -> [Int] {
      var result = [Int]()
      for mask in 0..<(1 << n) {
        var sum = 0
        for i in 0..<n {
          if mask & (1 << i) != 0 {
            sum += a[start + i]
          }
        }
        result.append(sum)
      }
      return result
    }

    let mid = a.count / 2
    let left = sums(0, mid)
    var right = sums(mid, a.count - mid)
    right.sort()

    func found(_ k: Int) -> Bool {
      for x in left {
        var lo = 0
        var hi = right.count
        while lo < hi {
          let m = (lo + hi) / 2
          if right[m] < k - x {
            lo = m + 1
          } else {
            hi = m
          }
        }
        if lo < right.count && right[lo] == k - x {
          return true
        }
      }
      return false
    }
    XCTAssertTrue(found(13))
    XCTAssertFalse(found(12))
    #endif
  }

  func test_singlePassInput() {
    let input = AnyIterator([3, 5, 6].makeIterator())
    XCTAssertEqual(input.subsetReductions(0, ^), [0, 3, 5, 6, 6, 5, 3, 0])
  }

  // ABC246 F
  func test_inclusionExclusionOverKeyRows() {
    func count(_ rows: [String], length: Int) -> Int {
      let masks = rows.map { row in
        row.utf8.reduce(0) { $0 | (1 << Int($1 - 97)) }
      }
      let common = masks.subsetReductions((1 << 26) - 1, &)
      var total = 0
      for subset in common.indices.dropFirst() {
        let letters = common[subset].nonzeroBitCount
        let words = (0..<length).reduce(1) { value, _ in value * letters }
        total += subset.nonzeroBitCount.isMultiple(of: 2) ? -words : words
      }
      return total
    }
    XCTAssertEqual(count(["ab", "ac"], length: 2), 7)
    XCTAssertEqual(count(["abcdefg", "hijklmnop", "qrstuv", "wxyz"], length: 3), 1352)
    XCTAssertEqual(count(["ab", "ab", "ab"], length: 2), 4)
  }
}
