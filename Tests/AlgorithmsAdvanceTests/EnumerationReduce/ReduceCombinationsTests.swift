import AlgorithmsAdvance
import AlgorithmsExtra
import Algorithms
import XCTest

final class ReduceCombinationsTests: XCTestCase {
  func testMatchesFlatReduce() {
    for input in [[Int](), [9, 7, 7]] {
      for k in 0...4 {
        func appendDigit(_ value: Int, _ digit: Int) -> Int { value * 10 + digit }
        let expected = (0..<k).lazy.flatReduce((next: input.startIndex, value: 0)) { state, depth in
          input.indices[state.next...].dropLast(k - depth - 1).lazy.map { i in
            (next: input.index(after: i), value: appendDigit(state.value, input[i]))
          }
        }.lazy.map(\.value)
        XCTAssertEqual(Array(input.reduceCombinations(ofCount: k, 0, appendDigit)), Array(expected))
      }
    }
  }

  func test_matchesCombinationsIncludingEmptyAndOversizedSelections() {
    let input = ["x", "b", "a", "b", "c"].dropFirst()
    for k in 0...5 {
      let expected = input.combinations(ofCount: k).map { $0.reduce(">", +) }
      XCTAssertEqual(Array(input.reduceCombinations(ofCount: k, ">", +)), expected)
    }
    XCTAssertEqual(Array([Int]().reduceCombinations(ofCount: 0, 1, *)), [1])
  }

  // ABC386 E — 少ない側を選び、除く側を選ぶときは全体の XOR から始める。
  func test_maximumXor() {
    let a = [1, 2, 4, 8, 16]
    for k in 0...a.count {
      let base = k <= a.count - k ? 0 : a.reduce(0, ^)
      let best = a.reduceCombinations(ofCount: min(k, a.count - k), base, ^).max()
      XCTAssertEqual(best, a.combinations(ofCount: k).map { $0.reduce(0, ^) }.max())
    }
  }

  // ABC358 C — 個数の小さい順に試し、全ての売り場を覆えたら止める。
  func test_minimumCover() {
    let shops = [0b001, 0b110, 0b011]
    let answer = (1...shops.count).first { k in
      shops.reduceCombinations(ofCount: k, 0, |).contains(0b111)
    }
    XCTAssertEqual(answer, 2)
  }

  func test_sharedPrefixAndEarlyExit() {
    var calls = 0
    let sums = (1...100).reduceCombinations(ofCount: 3, 0) { x, y in
      calls += 1
      return x + y
    }
    XCTAssertEqual(Array(sums.prefix(2)), [6, 7])
    XCTAssertEqual(calls, 4)
  }

  func test_filteredInput() {
    let forward = "abxba".lazy.filter { $0 != "x" }
    XCTAssertEqual(Array(forward.reduceCombinations(ofCount: 2, "") { $0 + String($1) }),
                   ["ab", "ab", "aa", "bb", "ba", "ba"])
  }
}
