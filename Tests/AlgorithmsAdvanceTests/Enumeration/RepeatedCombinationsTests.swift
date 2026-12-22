import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class RepeatedCombinationsTests: XCTestCase {
  func testMatchesFlatReduce() {
    for input in [[Int](), [9, 7, 7]] {
      for k in 0...4 {
        let expected = (0..<k).lazy.flatReduce([Int]()) { prefix, _ in
          (input.indices[(prefix.last ?? input.startIndex)...]).map { prefix + [$0] }
        }.lazy.map { positions in positions.map { input[$0] } }
        XCTAssertEqual(Array(input.repeatedCombinations(ofCount: k)), Array(expected))
      }
    }
  }

  func testInputOrderAndDistinctPositions() {
    let rows = [9, 7, 7].repeatedCombinations(ofCount: 2)
    let expected = [[9, 9], [9, 7], [9, 7], [7, 7], [7, 7], [7, 7]]
    XCTAssertEqual(Array(rows), expected)
    XCTAssertEqual(Array(rows), expected)
  }

  func testEmptySelections() {
    XCTAssertEqual(Array([Int]().repeatedCombinations(ofCount: 0)), [[]])
    XCTAssertEqual(Array([1].repeatedCombinations(ofCount: 0)), [[]])
    XCTAssertEqual(Array([Int]().repeatedCombinations(ofCount: 1)), [])
  }

  func testNondecreasingIndices() {
    for n in 0...4 {
      for k in 0...5 {
        let expected = (0..<n).repeatedPermutations(ofCount: k).filter {
          $0 == $0.sorted()
        }
        XCTAssertEqual(Array((0..<n).repeatedCombinations(ofCount: k)), expected)
      }
    }
  }

  func testPrefix() {
    let rows = "abc".repeatedCombinations(ofCount: 100)
    XCTAssertEqual(rows.prefix(3).map { $0.last! }, ["a", "b", "c"])
  }

  func testSliceWithRepeatedValues() {
    let input = "xbaa".dropFirst()
    XCTAssertEqual(input.repeatedCombinations(ofCount: 2).map { String($0) },
                   ["bb", "ba", "ba", "aa", "aa", "aa"])
  }
}
