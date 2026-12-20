import AtCoder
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

  private typealias Layer = [Int: Int]

  private func tables(_ text: [Character]) -> (left: [Layer], right: [Layer]) {
    let left = Array(text.frontierReductions(0, unit: 1, moves))
    let mirrored = text.reversed().map { c -> Character in
      c == "(" ? ")" : c == ")" ? "(" : "?"
    }
    let right = Array(mirrored.frontierReductions(0, unit: 1, moves).reversed())

    return (left, right)
  }

  private func replacements(_ text: [Character]) -> [[Int]] {
    let (left, right) = tables(text)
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

extension BracketTests {
  // ? を含まない断片は、相殺できない閉じ括弧と開き括弧だけを残せばよい。
  private struct Fragment: Hashable {
    let closes: Int
    let opens: Int

    init(_ text: String) {
      var c = 0, o = 0
      for letter in text {
        switch letter {
        case "(": o += 1
        case ")" where o > 0: o -= 1
        case ")": c += 1
        default: preconditionFailure()
        }
      }
      closes = c
      opens = o
    }

    private init(closes: Int, opens: Int) {
      self.closes = closes
      self.opens = opens
    }

    static func + (lhs: Self, rhs: Self) -> Self {
      let pairs = min(lhs.opens, rhs.closes)
      return Self(
        closes: lhs.closes + rhs.closes - pairs,
        opens: lhs.opens + rhs.opens - pairs)
    }

    func between(_ left: Layer, _ right: Layer) -> Int {
      left.reduce(0) { total, entry in
        let (balance, count) = entry
        guard balance >= closes else { return total }
        return total + count * right[balance - closes + opens, default: 0]
      }
    }
  }

  func testJoiningFragmentsAtEverySplit() {
    for n in 0...6 {
      for text in Array("()").repeatedPermutations(ofCount: n) {
        let whole = Fragment(String(text))
        for i in 0...n {
          for j in i...n {
            let a = Fragment(String(text[..<i]))
            let b = Fragment(String(text[i..<j]))
            let c = Fragment(String(text[j...]))
            XCTAssertEqual((a + b) + c, whole)
            XCTAssertEqual(a + (b + c), whole)
          }
        }
      }
    }
  }

  func testSplicingAnyFixedFragment() {
    let fragments = (0...3).flatMap { n in
      Array("()").repeatedPermutations(ofCount: n).map { String($0) }
    }
    for n in 0...4 {
      for text in Array("()?").repeatedPermutations(ofCount: n) {
        let (left, right) = tables(text)
        for l in 0...n {
          for r in l...n {
            for part in fragments {
              let edited = Array(text[..<l]) + Array(part) + Array(text[r...])
              let actual = Fragment(part).between(left[l], right[r])
              XCTAssertEqual(actual, bruteForce(edited))
            }
          }
        }
      }
    }
  }

  private func bruteForce(_ text: [Character]) -> Int {
    var balance = 0
    for (i, c) in text.enumerated() {
      if c == "?" {
        var copy = text
        copy[i] = "("
        let first = bruteForce(copy)
        copy[i] = ")"
        return first + bruteForce(copy)
      }
      balance += c == "(" ? 1 : -1
      if balance < 0 { return 0 }
    }
    return balance == 0 ? 1 : 0
  }

  func testSameNetChangeDoesNotGuaranteeSameAnswer() {
    let empty = [0: 1]
    XCTAssertEqual(Fragment("()").between(empty, empty), 1)
    XCTAssertEqual(Fragment(")(").between(empty, empty), 0)
    XCTAssertEqual(Fragment(")()(").between([1: 1], [1: 1]), 1)
  }
}

extension BracketTests {
  private struct Extremes: Equatable, SegTreeOperator {
    let low: Fragment
    let high: Fragment

    static var e: Self { Self(low: Fragment(""), high: Fragment("")) }

    static func letter(_ c: Character) -> Self {
      Self(low: Fragment(c == "(" ? "(" : ")"), high: Fragment(c == ")" ? ")" : "("))
    }

    static func op(_ x: Self, _ y: Self) -> Self {
      Self(low: x.low + y.low, high: x.high + y.high)
    }

    var possible: Bool {
      high.closes == 0 && low.opens == 0 && high.opens.isMultiple(of: 2)
    }
  }

  func testExistenceAfterEdits() {
    for n in 0...6 {
      for input in Array("()?").repeatedPermutations(ofCount: n) {
        var text = input
        var tree = SegTree<Extremes>(text.map(Extremes.letter))
        for i in 0...n {
          if i > 0 {
            text[i - 1] = "?"
            tree.set(i - 1, .letter("?"))
          }
          for j in 0...n {
            for k in j...n {
              XCTAssertEqual(tree.prod(j, k).possible, bruteForce(Array(text[j..<k])) > 0)
            }
          }
        }
      }
    }
  }

  func testExtremesLoseMultiplicity() {
    let a = "(??)".map(Extremes.letter).reduce(.e, Extremes.op)
    let b = "(?)?".map(Extremes.letter).reduce(.e, Extremes.op)
    XCTAssertEqual(a, b)
    XCTAssertEqual(bruteForce(Array("(??)")), 2)
    XCTAssertEqual(bruteForce(Array("(?)?")), 1)
  }

  private struct Distribution: Equatable {
    var counts: [Fragment: Int] = [:]

    static var unit: Self { Self(counts: [Fragment(""): 1]) }

    static func letter(_ c: Character) -> Self {
      if c == "?" { return Self(counts: [Fragment("("): 1, Fragment(")"): 1]) }
      return Self(counts: [Fragment(String(c)): 1])
    }

    static func + (lhs: Self, rhs: Self) -> Self {
      var result = Self()
      for (a, m) in lhs.counts {
        for (b, n) in rhs.counts {
          result.counts[a + b, default: 0] += m * n
        }
      }
      return result
    }
  }

  func testEveryContextRecoversDistribution() {
    for n in 0...5 {
      for text in Array("()?").repeatedPermutations(ofCount: n) {
        func summary(_ slice: ArraySlice<Character>) -> Distribution {
          slice.map(Distribution.letter).reduce(.unit, +)
        }
        let whole = summary(text[...])
        for i in 0...n {
          for j in i...n {
            let a = summary(text[..<i]), b = summary(text[i..<j]), c = summary(text[j...])
            XCTAssertEqual((a + b) + c, whole)
            XCTAssertEqual(a + (b + c), whole)
          }
        }

        func ways(_ i: Int, _ j: Int) -> Int {
          guard i >= 0, j >= 0 else { return 0 }
          let context = String(repeating: "(", count: i) + String(text) + String(repeating: ")", count: j)
          return bruteForce(Array(context))
        }
        var recovered = Distribution()
        for i in 0...n {
          for j in 0...n {
            let count = ways(i, j) - ways(i - 1, j - 1)
            if count != 0 {
              let key = Fragment(String(repeating: ")", count: i) + String(repeating: "(", count: j))
              recovered.counts[key] = count
            }
          }
        }
        XCTAssertEqual(recovered, whole)
      }
    }
  }
}
