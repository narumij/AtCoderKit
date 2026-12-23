import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class RecoveryTests: XCTestCase {
  // ARC060 C。選ばない枝を先にすると、差の和が0になる先頭の解は必ず空集合。
  func testARC060C() throws {
    for cards in (1...3).repeatedPermutations(ofCount: 4) {
      let differences = cards.map { $0 - 2 }
      // 末尾のカードを最下位ビットに置き、空集合だけを除く。
      let totals = cards.reversed().reduceSubsets((sum: 0, count: 0)) { total, card in
        (total.sum + card, total.count + 1)
      }
      let expected = totals.indices.dropFirst().filter { totals[$0].sum == 2 * totals[$0].count }
      for rank in 0...expected.count {
        let choices = try differences.flatReduceChoices(
          0, { [$0, $0 + $1] }, at: rank + 1, accepting: { $0 == 0 })
        let mask = choices.map { bits in bits.reduce(0) { 2 * $0 + $1 } }
        XCTAssertEqual(mask, rank == expected.count ? nil : expected[rank])
      }
    }
  }

  private struct Colors: Hashable {
    var red: [Int] = []
    var blue: [Int] = []
  }

  // 青、赤の順に分岐すると、列挙番号は先頭を最上位ビットとした塗り分けになる。
  private func colorings(_ letters: ArraySlice<Int>) -> some Sequence<Colors> {
    letters.lazy.flatReduce(Colors()) { colors, letter in
      var blue = colors, red = colors
      blue.blue.append(letter)
      red.red.append(letter)
      return [blue, red]
    }
  }

  // 右の先頭から i 文字を塗り、青を b 文字使ったら赤は i-b 文字。
  private func interleave(_ suffix: ArraySlice<Int>, matching target: Colors, at rank: Int) -> Int? {
    let blue = target.blue, red = target.red
    var ways = Array(repeating: Array(repeating: 0, count: red.count + 1), count: blue.count + 1)
    ways[blue.count][red.count] = 1
    for b in (0...blue.count).reversed() {
      for r in (0...red.count).reversed() where b + r < suffix.count {
        let value = suffix[suffix.startIndex + b + r]
        if b < blue.count && blue[b] == value { ways[b][r] += ways[b + 1][r] }
        if r < red.count && red[r] == value { ways[b][r] += ways[b][r + 1] }
      }
    }
    guard rank >= 0, rank < ways[0][0] else { return nil }
    var offset = rank
    var b = 0, r = 0, mask = 0
    for value in suffix {
      let skip = b < blue.count && blue[b] == value ? ways[b + 1][r] : 0
      mask <<= 1
      if offset < skip {
        b += 1
      } else {
        offset -= skip
        r += 1
        mask |= 1
      }
    }
    return mask
  }

  // AGC026 C。左半分の各塗り方を、対応できる右半分の件数だけの区間とみなす。
  private func coloring(_ letters: [Int], at rank: Int, rescan: Bool) -> Int? {
    guard rank >= 0 else { return nil }
    let n = letters.count / 2
    let rightHalf = letters.suffix(n)
    var counts: [Colors: Int] = [:]
    for colors in colorings(rightHalf) { counts[colors, default: 0] += 1 }
    var offset = rank
    for (left, colors) in colorings(letters.prefix(n)).enumerated() {
      // 左の青を逆に読むと右の赤になる。右の青は左の赤の逆順。
      let target = Colors(red: colors.blue.reversed(), blue: colors.red.reversed())
      let size = counts[target, default: 0]
      if offset >= size {
        offset -= size
        continue
      }
      if !rescan {
        return interleave(rightHalf, matching: target, at: offset).map { (left << n) | $0 }
      }
      // 右のマスクを保存せず、該当する組だけ元の順で数え直す。
      for (right, candidate) in colorings(rightHalf).enumerated() where candidate == target {
        if offset == 0 { return (left << n) | right }
        offset -= 1
      }
      return nil
    }
    return nil
  }

  func testAGC026C() {
    for n in 1...3 {
      for letters in (0...1).repeatedPermutations(ofCount: 2 * n) {
        var expected: [Int] = []
        for mask in 0..<(1 << (2 * n)) {
          var red: [Int] = [], blue: [Int] = []
          for i in letters.indices {
            if mask & (1 << (2 * n - 1 - i)) == 0 {
              blue.append(letters[i])
            } else {
              red.append(letters[i])
            }
          }
          if red.elementsEqual(blue.reversed()) { expected.append(mask) }
        }
        for rescan in [true, false] {
          for (rank, mask) in expected.enumerated() {
            XCTAssertEqual(coloring(letters, at: rank, rescan: rescan), mask)
          }
          XCTAssertNil(coloring(letters, at: expected.count, rescan: rescan))
        }
      }
    }
  }

  // ARC074 D。最大値を求める分割は重複してよいが、添字列を数えるなら境界を固定する。
  func testARC074D() {
    let n = 2
    for values in (1...2).repeatedPermutations(ofCount: 3 * n) {
      func score(_ indices: [Int]) -> Int {
        indices.prefix(n).reduce(0) { $0 + values[$1] }
          - indices.suffix(n).reduce(0) { $0 + values[$1] }
      }
      let all = Array(values.indices.combinations(ofCount: 2 * n))
      let best = all.map(score).max()!
      let expected = all.filter { score($0) == best }
      var overlapping = 0
      var unique: [[Int]] = []
      for cut in n...(2 * n) {
        let halves = [0..<cut, cut..<values.count]
        let choices = halves.map { Array($0.combinations(ofCount: n)) }
        for indices in choices.reduceProduct([Int](), +) where score(indices) == best {
          overlapping += 1
          if indices[n - 1] == cut - 1 { unique.append(indices) }
        }
      }
      XCTAssertEqual(Set(unique), Set(expected))
      XCTAssertEqual(unique.count, expected.count)
      if Set(values).count == 1 {
        XCTAssertEqual(overlapping, 21)
        XCTAssertEqual(unique.count, 15)
      }
    }
  }
}
