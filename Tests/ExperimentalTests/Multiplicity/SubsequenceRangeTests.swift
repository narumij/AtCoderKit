import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SubsequenceRangeTests: XCTestCase {
  // 固定した語が区間内の部分列として何通り現れるか。算術は 2^64 を法とする。
  private struct Table {
    let left: [[UInt64]]
    let right: [[UInt64]]

    init(text: [Character], word: [Character]) {
      right = Self.suffixCounts(text, word, undo: false)
      left = Self.suffixCounts(text, Array(word.reversed()), undo: true)
    }

    // 各境界までの入力で、word[i...] を作る件数だけを保存する。
    // 追加は降順。取り消しは反転した語を昇順に更新し、同じ文字の連鎖も含める。
    // 逆行列の符号は遷移の長さだけで決まるため、問い合わせ時に付ける。
    private static func suffixCounts(_ text: [Character], _ word: [Character], undo: Bool) -> [[UInt64]] {
      let m = word.count
      var columns = Array(repeating: Array(repeating: UInt64(0), count: m + 1), count: m + 1)
      for i in 0...m { columns[i][i] = 1 }
      var saved = [columns[m]]
      let order = undo ? Array(word.indices) : Array(word.indices.reversed())
      for letter in text {
        for j in order where word[j] == letter {
          for i in 0...j { columns[j + 1][i] &+= columns[j][i] }
        }
        saved.append(columns[m])
      }
      return saved
    }

    // 左境界までの遷移を逆順に取り消し、右境界までの遷移と合成する。
    func count(in range: Range<Int>) -> UInt64 {
      let a = left[range.lowerBound], b = right[range.upperBound]
      var result: UInt64 = 0
      for k in b.indices {
        let term = a[a.count - 1 - k] &* b[k]
        if k.isMultiple(of: 2) { result &+= term } else { result &-= term }
      }
      return result
    }
  }

  func testAllBinaryWordsAndRanges() {
    for n in 0...6 {
      for text in Array("ab").repeatedPermutations(ofCount: n) {
        var counts: [Range<Int>: [[Character]: UInt64]] = [:]
        for l in 0...n {
          for r in l...n {
            for selected in text[l..<r].combinations(ofCount: 0...3) {
              counts[l..<r, default: [:]][selected, default: 0] += 1
            }
          }
        }
        for m in 0...3 {
          for word in Array("ab").repeatedPermutations(ofCount: m) {
            let table = Table(text: text, word: word)
            for (range, all) in counts {
              XCTAssertEqual(table.count(in: range), all[word, default: 0])
            }
          }
        }
      }
    }
  }

  func testRemovingOneLetterFromRepeatedPattern() {
    let table = Table(text: Array("aaa"), word: Array("aa"))
    XCTAssertEqual(table.count(in: 0..<3), 3)
    XCTAssertEqual(table.count(in: 1..<3), 1)
    XCTAssertEqual(table.count(in: 1..<2), 0)
  }

  func testCancellationAfterOverflowInPrefixes() {
    let table = Table(text: Array(repeating: "a", count: 100), word: Array(repeating: "a", count: 40))
    XCTAssertEqual(table.count(in: 59..<100), 41)
    XCTAssertEqual(table.count(in: 60..<100), 1)
    XCTAssertEqual(table.count(in: 61..<100), 0)
  }

  func testMiddleNeedsMoreThanPrefixAndSuffixCounts() {
    let word = Array("abc")
    let b = Table(text: ["b"], word: word)
    let x = Table(text: ["x"], word: word)
    XCTAssertEqual(b.left, x.left)
    XCTAssertEqual(b.right, x.right)
    XCTAssertEqual(Table(text: Array("abc"), word: word).count(in: 0..<3), 1)
    XCTAssertEqual(Table(text: Array("axc"), word: word).count(in: 0..<3), 0)
  }
}
