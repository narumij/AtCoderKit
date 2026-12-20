import Algorithms
import AlgorithmsExtra
import XCTest

final class OccurrencePlacementTests: XCTestCase {
  // AGC008 D。値と位置を 0 始まりに統一。値 i は指定位置の前に i 個、後に n-i-1 個必要。
  private func arrange(_ positions: [Int]) -> [Int]? {
    let n = positions.count
    let order = positions.indices.sorted { positions[$0] < positions[$1] }
    let fixed = positions.indices.keyed { positions[$0] }
    let before = order.lazy.flatMap { i in repeatElement(i, count: i) }
    let after = order.lazy.flatMap { i in repeatElement(i, count: n - i - 1) }
    var left = before.makeIterator()
    var right = after.makeIterator()
    return (0..<(n * n)).compactCollect { slot in
      if let i = fixed[slot] { return i }
      if let i = left.next() { return slot < positions[i] ? i : nil }
      guard let i = right.next(), positions[i] < slot else { return nil }
      return i
    }
  }

  private func designated(_ row: [Int], n: Int) -> [Int] {
    let indices = row.indices.grouped { row[$0] }
    return (0..<n).map { indices[$0]![$0] }
  }

  func testAllDesignatedPositions() {
    for n in 1...3 {
      let source = (0..<n).flatMap { repeatElement($0, count: n) }
      let feasible = Set(source.uniquePermutations().map { designated($0, n: n) })
      for positions in (0..<(n * n)).permutations(ofCount: n) {
        let answer = arrange(positions)
        XCTAssertEqual(answer != nil, feasible.contains(positions))
        if let answer {
          XCTAssertEqual(answer.sorted(), source)
          XCTAssertEqual(designated(answer, n: n), positions)
        }
      }
    }
  }

  func testLargeBlocks() throws {
    let n = 500
    let positions = (0..<n).map { $0 * (n + 1) }
    let row = try XCTUnwrap(arrange(positions))
    XCTAssertEqual(designated(row, n: n), positions)
  }
}
