import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

// ABC312 D の追加実験。各位置を一か所だけ書き換えた場合の完成数を求める。
final class BracketTests: XCTestCase {
  private func moves(_ balance: Int, _ c: Character) -> [Int] {
    var result: [Int] = []
    if c != ")" { result.append(balance + 1) }
    if c != "(", balance > 0 { result.append(balance - 1) }
    return result
  }

  private func replacements(_ text: [Character]) -> [[Int]] {
    let left = Array(text.frontierReductions(0, unit: 1, moves))
    let mirrored = text.reversed().map { c -> Character in
      c == "(" ? ")" : c == ")" ? "(" : "?"
    }
    let right = Array(mirrored.frontierReductions(0, unit: 1, moves).reversed())

    return text.indices.map { i in
      let before = left[i], after = right[i + 1]
      func count(_ step: Int) -> Int {
        before.reduce(0) { sum, pair in
          sum + pair.value * after[pair.key + step, default: 0]
        }
      }
      return [count(1), count(-1)]
    }
  }

  func testEveryReplacement() {
    for n in 0...6 {
      let valid = Array("()").repeatedPermutations(ofCount: n).filter { word in
        var open = 0
        for c in word {
          open += c == "(" ? 1 : -1
          if open < 0 { return false }
        }
        return open == 0
      }
      for text in Array("()?").repeatedPermutations(ofCount: n) {
        let actual = replacements(text)
        for i in text.indices {
          let expected = Array("()").map { c in
            valid.filter { word in
              word[i] == c && text.indices.allSatisfy { j in
                j == i || text[j] == "?" || text[j] == word[j]
              }
            }.count
          }
          XCTAssertEqual(actual[i], expected)
        }
      }
    }
  }

  func testImpossibleInputCanBeRepaired() {
    XCTAssertEqual(replacements(Array("))")), [[1, 0], [0, 0]])
    XCTAssertEqual(replacements(Array("????")), [[2, 0], [1, 1], [1, 1], [0, 2]])
  }
}
