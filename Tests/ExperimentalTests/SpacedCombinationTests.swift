import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SpacedCombinationTests: XCTestCase {
  // 0..<n の列で隣り合う要素の最小差を指定する。差 0 は重複可、差 1 は通常の組合せ。
  // 隣ごとに差が違っても、補正量が入力から決まれば同じ式を使える。
  private func check(_ n: Int, gaps: [Int], expected: [[Int]],
                     file: StaticString = #filePath, line: UInt = #line) {
    let offsets = gaps.reductions(0) { $0 + $1 - 1 }
    let width = n - offsets.last!
    let k = offsets.count
    let rows = (0..<max(0, width)).combinations(ofCount: k).map { zip($0, offsets).map(+) }
    XCTAssertEqual(rows, expected, file: file, line: line)
    for (i, row) in expected.enumerated() {
      let positions = zip(row, offsets).map(-)
      XCTAssertEqual(rankCombination(of: width, positions: positions), i, file: file, line: line)
      let restored = unrankCombination(of: width, taking: k, at: i)
      XCTAssertEqual(restored.map { zip($0, offsets).map(+) }, row, file: file, line: line)
    }
    XCTAssertNil(unrankCombination(of: width, taking: k, at: expected.count), file: file, line: line)
  }

  func testVariableGapsAgainstAllRows() {
    for n in 0...5 {
      for k in 1...4 {
        for gaps in [0, 1, 2].repeatedPermutations(ofCount: k - 1) {
          let expected = (0..<n).repeatedPermutations(ofCount: k).filter { row in
            gaps.indices.allSatisfy { row[$0 + 1] - row[$0] >= gaps[$0] }
          }
          check(n, gaps: gaps, expected: expected)
        }
      }
    }
  }

  // ABC165 C の候補列。0 始まりで列挙してから 1 を足せばよい。
  func testNondecreasing() {
    check(3, gaps: [0, 0, 0, 0], expected: Array((0..<3).repeatedCombinations(ofCount: 5)))
  }

  // ABC382 D の候補列。必要な間隔を空けて再帰する方法と比較する。
  func testKeepDistance() {
    var rows: [[Int]] = []
    func visit(_ prefix: [Int], from start: Int) {
      guard prefix.count < 4 else { rows.append(prefix); return }
      guard start < 35 else { return }
      for x in start..<35 { visit(prefix + [x], from: x + 10) }
    }
    visit([], from: 0)
    check(35, gaps: [10, 10, 10], expected: rows)
  }
}
