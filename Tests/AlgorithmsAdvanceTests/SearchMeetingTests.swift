import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SearchMeetingTests: XCTestCase {
  // ABC336 F の入力例 1。180 度回転は自身が逆操作になる。
  func testRotationPuzzle() {
    let start = [9, 4, 3, 2, 1, 8, 7, 6, 5]
    let goal = Array(1...9)
    func moves(_ board: [Int]) -> [[Int]] {
      [0, 1, 3, 4].map { i in
        var next = board
        next.swapAt(i, i + 4)
        next.swapAt(i + 1, i + 3)
        return next
      }
    }
    let solution = bidirectionalBFS(from: start, to: goal, through: 20,
                                    forward: moves, backward: moves)
    XCTAssertEqual(solution?.distance, 2)
    for limit in 0...2 {
      let bounded = bidirectionalBFS(from: start, to: goal, through: limit,
                                    forward: moves, backward: moves)
      XCTAssertEqual(bounded?.distance, limit == 2 ? 2 : nil)
    }
  }

  // 部分和の段数は入力長で固定。同じ選択列が各段で一度ずつ合流する。
  func testEveryCutCountsEachChoiceOnce() {
    let weights = [0, 2, 1, 2, 0, 3]
    let sums = weights.subsetReductions(0, +)
    let forward = Array(weights.frontierReductions(0, unit: 1) { [$0, $0 + $1] })
    for target in -1...9 {
      let expected = sums.filter { $0 == target }.count
      let backward = Array(weights.reversed().frontierReductions(target, unit: 1) { [$0, $0 - $1] })
      for i in 0...weights.count {
        let suffix = backward[weights.count - i]
        let count = forward[i].reduce(0) { $0 + $1.value * (suffix[$1.key] ?? 0) }
        XCTAssertEqual(count, expected)
      }
    }
  }

  func testExactLengthVersusShortestPath() {
    let graph = [[1, 2], [2], []]
    let incoming = [[], [0], [0, 1]]
    let shortest = bidirectionalBFS(from: 0, to: 2, forward: { graph[$0] }, backward: { incoming[$0] })
    XCTAssertEqual(shortest?.distance, 1)
    let layers = Array((0..<2).frontierReductions(0, unit: 1) { v, _ in graph[v] })
    XCTAssertEqual(layers[1][2], 1)
    XCTAssertEqual(layers[2][2], 1)
  }
}
