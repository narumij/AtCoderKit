import XCTest

final class TreeMessagesTests: XCTestCase {
  // ARC063 E. 指定値 + 距離の最小値を全頂点で求め、指定値と全辺を検査する。
  func testIntegersOnTree() {
    let g = [[1, 2], [0], [0, 3, 4], [2], [2]]
    func solve(_ fixed: [Int: Int]) -> [Int]? {
      let inf = Int.max / 2
      let messages = treeMessages(g, identity: inf, merging: min) { v, _, rest in
        min(fixed[v] ?? inf, rest) + 1
      }
      let a = g.indices.map { messages[$0].reduce(fixed[$0] ?? inf, min) }
      guard fixed.allSatisfy({ a[$0.key] == $0.value }) else { return nil }
      for v in g.indices where g[v].contains(where: { abs(a[v] - a[$0]) != 1 }) { return nil }
      return a
    }
    XCTAssertEqual(solve([1: 6, 4: 7]), [7, 6, 8, 9, 7])
    XCTAssertNil(solve([1: 6, 3: 3, 4: 7]))
    XCTAssertNil(solve([0: 0, 1: 0]))
  }

  // AGC005 F の前処理。辺を切った両側の頂点数を求める。
  func testCutSizes() {
    let g = [[1, 2], [0], [3, 0, 4], [2], [2]]
    var calls = 0
    let sizes = treeMessages(g, identity: 0, merging: +) { _, _, rest in
      calls += 1
      return rest + 1
    }
    XCTAssertEqual(sizes, [[1, 3], [4], [1, 2, 1], [4], [4]])
    XCTAssertEqual(calls, 2 * (g.count - 1))
  }

  func testOrderAndSingleVertex() {
    let g = [[1, 2], [0], [3, 0, 4], [2], [2]]
    let messages = treeMessages(g, identity: "", merging: +) { v, _, rest in "("+String(v)+rest+")" }
    XCTAssertEqual(messages[3], ["(2(0(1))(4))"])
    XCTAssertEqual(treeMessages([[]], identity: 0, merging: +) { _, _, x in x }, [[]])
  }

  func testLongPath() {
    let n = 20_000
    let g = (0..<n).map { i in [i-1, i+1].filter { (0..<n).contains($0) } }
    let sizes = treeMessages(g, identity: 0, merging: +) { _, _, rest in rest + 1 }
    XCTAssertEqual(sizes[n/2], [n/2, n/2-1])
  }
}
