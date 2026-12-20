import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class FlatReduceChoicesTests: XCTestCase {
  func testSubsetSumWithDuplicateWeights() throws {
    let weights = [0, 2, 1, 2, 0]
    func step(_ sum: Int, _ weight: Int) -> [Int] { [sum, sum + weight] }
    let sums = Array(weights.flatReduce(0, step))
    for target in 0...6 {
      let matches = sums.indices.filter { sums[$0] == target }
      for rank in -1...matches.count {
        let path = try weights.flatReduceChoices(0, step, at: rank) { $0 == target }
        let expected = matches.indices.contains(rank) ? matches[rank] : nil
        XCTAssertEqual(path?.reduce(0) { 2 * $0 + $1 }, expected)
        if let path { XCTAssertEqual(path.count, weights.count) }
      }
    }
  }

  func testDeadEndsAndEmptyInput() throws {
    func step(_ x: Int, _: Int) -> [Int] { x == 0 ? [1, 0, 0] : [] }
    XCTAssertEqual(try [Int]().flatReduceChoices(0, step, at: 0) { _ in true }, [])
    XCTAssertNil(try [Int]().flatReduceChoices(0, step, at: 0) { _ in false })
    XCTAssertEqual(try [1, 2].flatReduceChoices(0, step, at: 2) { $0 == 0 }, [2, 1])
  }

  func testMoreThanIntMaxAcceptedPaths() throws {
    let path = try (0..<100).flatReduceChoices(0, { s, _ in [s, s] }, at: Int.max) { _ in true }
    let ones = Int.bitWidth - 1
    XCTAssertEqual(path, Array(repeating: 0, count: 100 - ones) + Array(repeating: 1, count: ones))
  }
}
