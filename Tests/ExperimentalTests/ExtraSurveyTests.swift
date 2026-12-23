import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ExtraSurveyTests: XCTestCase {
  // ABC221 C — 各組の中は降順にする。空の組や 0 だけの組の積は 0。
  func testSelectMul() {
    for n in 2...6 {
      for a in [0, 1, 7].repeatedCombinations(ofCount: n) where a.filter({ $0 > 0 }).count >= 2 {
        let products = a.sorted(by: >).lazy.flatReduce((0, 0)) { pair, d in
          let (x, y) = pair
          return [(10 * x + d, y), (x, 10 * y + d)]
        }
        let actual = products.map { $0 * $1 }.max()
        let numbers = a.sorted(by: >).reduceSubsets(0) { 10 * $0 + $1 }
        let paired = zip(numbers, numbers.reversed()).map(*).max()
        XCTAssertEqual(paired, actual)
        var expected = 0
        for p in a.uniquePermutations() where p[0] != 0 {
          for i in 1..<n where p[i] != 0 {
            let left = p.prefix(i).reduce(0) { 10 * $0 + $1 }
            let right = p.dropFirst(i).reduce(0) { 10 * $0 + $1 }
            expected = max(expected, left * right)
          }
        }
        XCTAssertEqual(actual, expected)
      }
    }
  }

  // ABC374 C — 分け方と、その左右を入れ替えた分け方の片方だけを見る。
  func testWorkloadComplements() {
    for n in 1...6 {
      for times in [1, 2, 3].repeatedPermutations(ofCount: n) {
        let sums = times.reduceSubsets(0, +)
        let best = zip(sums.prefix(sums.count / 2), sums.reversed()).map { max($0, $1) }.min()
        let total = times.reduce(0, +)
        XCTAssertEqual(best, sums.map { max($0, total - $0) }.min())
      }
    }
  }

  // AGC026 C — 右半分を逆から読んで色を交換する。重複する組も件数に含める。
  func testColorComplements() {
    struct Pair: Hashable {
      let red: String
      let blue: String
      init(_ red: String, _ blue: String) {
        self.red = red
        self.blue = blue
      }
    }
    func pairs(_ half: [String]) -> [Pair] {
      let words = half.reduceSubsets("", +)
      return zip(words, words.reversed()).map(Pair.init)
    }
    for n in 1...4 {
      for text in ["a", "b"].repeatedPermutations(ofCount: 2 * n) {
        let left = pairs(Array(text.prefix(n)))
        let right = pairs(Array(text.suffix(n).reversed()))
        let counts = Dictionary(grouping: right, by: { $0 }).mapValues(\.count)
        let actual = left.reduce(0) { $0 + counts[$1, default: 0] }
        var expected = 0
        for mask in 0..<(1 << text.count) {
          var red = "", blue = ""
          for i in text.indices {
            if mask & (1 << i) == 0 { red += text[i] } else { blue += text[i] }
          }
          if red.elementsEqual(blue.reversed()) { expected += 1 }
        }
        XCTAssertEqual(actual, expected)
      }
    }
  }

  // ABC413 B、ABC307 B — 同じ二語の重複と、連結後の文字列の重複は異なる。
  func testTwoWords() {
    for words in [["a", "ab", "aa", "b"], ["a", "a", "b"], ["ab", "ab", "cd"], ["a"]] {
      let joined = words.reduceUniquePermutations(ofCount: 2, "", +)
      var expected: [String] = []
      for i in words.indices {
        for j in words.indices where i != j { expected.append(words[i] + words[j]) }
      }
      XCTAssertEqual(Set(joined), Set(expected))
      XCTAssertEqual(joined.contains { $0.elementsEqual($0.reversed()) },
                     expected.contains { $0.elementsEqual($0.reversed()) })
    }
    let joined = ["a", "ab", "aa", "b"].reduceUniquePermutations(ofCount: 2, "", +)
    XCTAssertEqual(joined.filter { $0 == "aab" }.count, 2)
  }

  // ARC146 A — 連結後の桁数は最大の3枚を選べば固定される。
  func testThreeCards() {
    for cards in [1, 9, 10, 91, 99].repeatedCombinations(ofCount: 5) {
      let best = cards.max(count: 3).map(String.init).reducePermutations("", +).max()
      let expected = cards.permutations(ofCount: 3).map { Int($0.map(String.init).joined())! }.max()
      XCTAssertEqual(best.map { Int($0)! }, expected)
    }
  }

  // ABC320 C — 停止順を変え、各リールで次に止められる時刻を探す。
  func testReelOrder() {
    for m in 1...3 {
      let candidates = Array([0, 1].repeatedPermutations(ofCount: m))
      for reels in candidates.repeatedPermutations(ofCount: 3) {
        let digits = reels.dropFirst().reduce(Set(reels[0])) { $0.intersection($1) }
        let best = digits.compactMap { digit in
          reels.reducePermutations(-1) { t, reel in
            ((t + 1)...(t + m)).first { reel[$0 % m] == digit }!
          }.min()
        }.min()
        var expected: Int?
        for i in 0..<(3 * m) {
          for j in 0..<(3 * m) where j != i && reels[0][i % m] == reels[1][j % m] {
            for k in 0..<(3 * m) where k != i && k != j && reels[0][i % m] == reels[2][k % m] {
              expected = min(expected ?? Int.max, max(i, j, k))
            }
          }
        }
        XCTAssertEqual(best, expected)
      }
    }
  }

  // ABC321 C — 空集合と数字 0 はどちらも 0。先頭の空集合だけを除く。
  func testDecreasingDigits() {
    let digits = (0...9).reversed()
    let numbers = digits.reduceSubsets(0) { 10 * $0 + $1 }.dropFirst().sorted()
    let expected = digits.combinations(ofCount: 1...).map { $0.reduce(0) { 10 * $0 + $1 } }.sorted()
    XCTAssertEqual(numbers, expected)
  }

  // ABC384 C — 名前と得点を同じ選択で更新する。
  func testNamesAndScores() {
    let scores = [5, 3, 3, 2, 1]
    let names = Array("ABCDE")
    let entries = zip(names, scores).reduceSubsets(("", 0)) { entry, item in
      (entry.0 + String(item.0), entry.1 + item.1)
    }.dropFirst()
    XCTAssertEqual(entries.count, 31)
    for (i, entry) in entries.enumerated() {
      let chosen = scores.indices.filter { (i + 1) & (1 << $0) != 0 }
      XCTAssertEqual(entry.0, String(chosen.map { names[$0] }))
      XCTAssertEqual(entry.1, chosen.reduce(0) { $0 + scores[$1] })
    }
  }

  // ARC017 C — 集計値から添字を取り出すと、そのまま解のマスクになる。
  func testRecoverMasks() {
    for a in [0, 1, 2].repeatedPermutations(ofCount: 5) {
      let sums = a.reduceSubsets(0, +)
      for target in 0...10 {
        let expected = (0..<32).filter { mask in
          a.indices.filter { mask & (1 << $0) != 0 }.reduce(0) { $0 + a[$1] } == target
        }
        XCTAssertEqual(sums.indices.filter { sums[$0] == target }, expected)
      }
      let right = Array(a.reversed().frontierReductions(0, unit: 1) { [$0, $0 + $1] }.reversed())
      for i in 0...a.count {
        let counts = Dictionary(grouping: a[i...].reduceSubsets(0, +), by: { $0 }).mapValues(\.count)
        XCTAssertEqual(right[i], counts)
      }
    }
  }

  // ABC114 C — 桁数を変えるたびに先頭の桁から作り直さない。
  func testNumbersOfEveryLength() {
    let layers = repeatElement([3, 5, 7], count: 5).productReductions(0) { 10 * $0 + $1 }
    let numbers = layers.dropFirst().joined()
    for limit in [357, 575, 999, 77777] {
      let actual = numbers.prefix { $0 <= limit }.count { Set(String($0)).count == 3 }
      let expected = (1...limit).count { Set(String($0)) == Set("357") }
      XCTAssertEqual(actual, expected)
    }
  }
}
