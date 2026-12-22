import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SplitSearchTests: XCTestCase {
  // ARC017 C。上位ビットは左から全列挙し、下位ビットは残りの和から復元する。
  private struct Packing {
    let weights: [Int]
    let cut: Int
    let suffix: [[Int: Int]]

    init(_ weights: [Int], cut: Int) {
      self.weights = weights
      self.cut = cut
      var tables = Array(repeating: [Int: Int](), count: weights.count + 1)
      tables[weights.count] = [0: 1]
      for i in (cut..<weights.count).reversed() {
        var next = tables[i + 1]
        for (sum, count) in tables[i + 1] {
          next[sum + weights[i], default: 0] += count
        }
        tables[i] = next
      }
      suffix = tables
    }

    // 左を一巡する候補数と右の保存件数の和。復元時間の測定値ではない。
    var entries: Int { (1 << cut) + suffix.reduce(0) { $0 + $1.count } }

    func mask(sum: Int, at rank: Int) -> Int? {
      guard rank >= 0 else { return nil }
      var offset = rank
      // 上位桁から「選ばない、選ぶ」の順に分岐すると列挙番号が上位ビットになる。
      let remainders = weights.prefix(cut).lazy.flatReduce(sum) { need, weight in
        [need, need - weight]
      }
      for (prefix, remainder) in remainders.enumerated() {
        let count = suffix[cut][remainder, default: 0]
        if offset >= count {
          offset -= count
          continue
        }
        var need = remainder
        var mask = prefix
        for i in cut..<weights.count {
          let skip = suffix[i + 1][need, default: 0]
          mask <<= 1
          if offset >= skip {
            offset -= skip
            need -= weights[i]
            mask |= 1
          }
        }
        return mask
      }
      return nil
    }
  }

  func testARC017C() {
    for weights in (1...3).repeatedPermutations(ofCount: 4) {
      let groups = Dictionary(grouping: 0..<16) { mask in
        weights.indices.reduce(0) { $0 + (mask & (8 >> $1) == 0 ? 0 : weights[$1]) }
      }
      for cut in 0...weights.count {
        let packing = Packing(weights, cut: cut)
        for sum in 0...13 {
          let answers = groups[sum, default: []]
          for (i, mask) in answers.enumerated() {
            XCTAssertEqual(packing.mask(sum: sum, at: i), mask)
          }
          XCTAssertNil(packing.mask(sum: sum, at: answers.count))
        }
      }
    }
  }

  func testSplitDependsOnOrder() {
    let weights = [16, 32, 64, 128] + Array(repeating: 1, count: 8)
    func costs(_ a: [Int]) -> [Int] {
      (0...a.count).map { Packing(a, cut: $0).entries }
    }
    let forward = costs(weights)
    let backward = costs(Array(weights.reversed()))
    XCTAssertEqual(forward.min(), 61)
    XCTAssertEqual(forward.firstIndex(of: 61), 4)
    XCTAssertEqual(forward[6], 92)
    XCTAssertEqual(backward.min(), 175)
    XCTAssertEqual(backward.firstIndex(of: 175), 6)
  }

  // ARC061 C。左の確定済みの和を s、末尾の数を x とすると右の全候補の総和は a*s+b*x+c。
  private func expressionSum(_ digits: [Int], cut: Int) -> Int {
    var a = 1, b = 1, c = 0
    for d in digits.dropFirst(cut).reversed() {
      // 連結すると (s, 10x+d)、区切ると (s+x, d)。
      (a, b, c) = (2 * a, 10 * b + a, 2 * (b * d + c))
    }
    // 左側は桁をつなぐか、直前の項を確定して新しい項を始める。
    let left = digits[1..<cut].lazy.flatReduce((sum: 0, last: digits[0])) { value, digit in
      [(value.sum, 10 * value.last + digit), (value.sum + value.last, digit)]
    }
    return left.reduce(0) { $0 + (a * $1.sum + b * $1.last + c) }
  }

  func testARC061C() {
    for n in 1...6 {
      for digits in [1, 9].repeatedPermutations(ofCount: n) {
        var total = 0
        for mask in 0..<(1 << (n - 1)) {
          var text = String(digits[0])
          for i in 1..<n {
            if mask & (1 << (i - 1)) != 0 { text += "+" }
            text += String(digits[i])
          }
          total += text.split(separator: "+").reduce(0) { $0 + Int($1)! }
        }
        for cut in 1...n { XCTAssertEqual(expressionSum(digits, cut: cut), total) }
      }
    }
  }

  // AGC026 C。左が決まった後、右の同じ文字の連続区間をまとめて数える。
  private func mergeCount(_ text: ArraySlice<Int>, _ blue: ArraySlice<Int>, _ red: ArraySlice<Int>) -> Int {
    guard text.count == blue.count + red.count else { return 0 }
    guard let first = text.first else { return 1 }
    let n = text.prefix { $0 == first }.count
    let b = blue.prefix { $0 == first }.count
    let r = red.prefix { $0 == first }.count
    guard b + r >= n else { return 0 }
    var total = 0
    for k in max(0, n - r)...min(b, n) {
      let ways = (0..<k).reduce(1) { $0 * (n - $1) / ($1 + 1) }
      total += ways * mergeCount(text.dropFirst(n), blue.dropFirst(k), red.dropFirst(n - k))
    }
    return total
  }

  // 件数は区間ごとに求めるが、順位をたどるときは先頭の色だけを固定する。
  private func mergeMask(_ text: [Int], blue: [Int], red: [Int], rank: Int) -> Int? {
    var b = blue[...], r = red[...], offset = rank, mask = 0
    guard rank >= 0, rank < mergeCount(text[...], b, r) else { return nil }
    for (i, value) in text.enumerated() {
      let count = b.first == value ? mergeCount(text[(i + 1)...], b.dropFirst(), r) : 0
      mask <<= 1
      if offset < count {
        b = b.dropFirst()
      } else {
        r = r.dropFirst()
        offset -= count
        mask |= 1
      }
    }
    return mask
  }

  private struct Streams: Hashable {
    var blue: [Int] = []
    var red: [Int] = []
  }

  func testAGC026CRuns() {
    let length = 6
    let colorings = (0...1).repeatedPermutations(ofCount: length).map { colors in
      (colors, colors.reduce(0) { 2 * $0 + $1 })
    }
    XCTAssertEqual(colorings.map(\.1), Array(0..<(1 << length)))
    for text in (0...1).repeatedPermutations(ofCount: length) {
      var groups: [Streams: [Int]] = [:]
      for (colors, mask) in colorings {
        var key = Streams()
        for (value, color) in zip(text, colors) {
          if color == 0 { key.blue.append(value) } else { key.red.append(value) }
        }
        groups[key, default: []].append(mask)
      }
      for (key, masks) in groups {
        for (rank, mask) in masks.enumerated() {
          XCTAssertEqual(mergeMask(text, blue: key.blue, red: key.red, rank: rank), mask)
        }
        XCTAssertNil(mergeMask(text, blue: key.blue, red: key.red, rank: masks.count))
      }
    }
  }
}
