import AlgorithmsExtra
import XCTest

final class SelectionHistoryTests: XCTestCase {
  // 根を除いた経路を flatSelections で作り、初期値を先頭に戻す。
  private func paths(
    _ depth: Int, _ step: @escaping (Int, Int) -> [Int]
  ) -> [[Int]] {
    (0..<depth).lazy.flatSelections { (prefix: [Int], level) in
      step(prefix.last ?? 0, level)
    }.map { [0] + $0 }
  }

  func testEqualPreorderAndLeavesDoNotDeterminePaths() {
    // A: 0→1→2, 0→2（行き止まり）
    // B: 0→1（行き止まり）, 0→2→2
    func a(_ node: Int, _ level: Int) -> [Int] {
      level == 0 ? [1, 2] : node == 1 ? [2] : []
    }
    func b(_ node: Int, _ level: Int) -> [Int] {
      level == 0 ? [1, 2] : node == 2 ? [2] : []
    }
    let levels = 0..<2
    XCTAssertEqual(Array(levels.lazy._flatReductions(0, a)), [0, 1, 2, 2])
    XCTAssertEqual(Array(levels.lazy._flatReductions(0, b)), [0, 1, 2, 2])
    XCTAssertEqual(Array(levels.lazy.flatReduce(0, a)), [2])
    XCTAssertEqual(Array(levels.lazy.flatReduce(0, b)), [2])
    XCTAssertEqual(paths(2, a), [[0, 1, 2]])
    XCTAssertEqual(paths(2, b), [[0, 2, 2]])
  }

  func testPathsAgainstRecursion() {
    let choices = [[], [0], [1], [0, 1], [1, 0], [1, 1]]
    for table in choices.repeatedPermutations(ofCount: 2) {
      func step(_ node: Int, _ level: Int) -> [Int] { table[node ^ (level % 2)] }
      for n in 0...5 {
        var expected = [[Int]]()
        func visit(_ path: [Int]) {
          if path.count == n + 1 { expected.append(path); return }
          for next in step(path.last!, path.count - 1) { visit(path + [next]) }
        }
        visit([0])
        let histories = paths(n, step)
        XCTAssertEqual(histories, expected)
        XCTAssertEqual((0..<n).flatReductions(0, step), expected)
        XCTAssertEqual(Array((0..<n).lazy.flatReductions(0, step)), expected)
        XCTAssertEqual(histories.map { $0.last! }, Array((0..<n).lazy.flatReduce(0, step)))
      }
    }
  }

  // ABC233 C。同じ数が書かれた玉も、添字を残すと選んだ玉を区別できる。
  func testRestoreBallIndices() {
    let bags = [[2, 2, 3], [3, 2], [1, 4]]
    typealias Choice = (index: Int, rest: Int)
    let answers = bags.lazy.flatSelections { (path: [Choice], bag) -> [Choice] in
      let rest = path.last?.rest ?? 6
      return bag.indices.compactMap { i in
        rest % bag[i] == 0 ? (i, rest / bag[i]) : nil
      }
    }.filter { $0.last?.rest == 1 }
    XCTAssertEqual(answers.map { $0.map { $0.index } }, [[0, 0, 0], [1, 0, 0], [2, 1, 0]])
  }
}
