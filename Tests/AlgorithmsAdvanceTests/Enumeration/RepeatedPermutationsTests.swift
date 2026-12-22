import AlgorithmsAdvance
import XCTest

final class RepeatedPermutationsTests: XCTestCase {
  func testRepeatedPermutations() {
    XCTAssertEqual(Array([Int]().repeatedPermutations(ofCount: 0)), [[]])
    XCTAssertEqual(Array([Int]().repeatedPermutations(ofCount: 1)), [])
    let rows = (0..<3).repeatedPermutations(ofCount: 3)
    XCTAssertEqual(Array(rows), (0..<27).map { [$0 / 9, $0 / 3 % 3, $0 % 3] })
    let first = (0..<2).repeatedPermutations(ofCount: 100).prefix(2)
    XCTAssertEqual(first.map { $0.last! }, [0, 1])
  }
}
