import AtCoder
import XCTest

import AlgorithmsAdvance
import AlgorithmsExtra
import AtCoderLectures

final class TwoSATTests: XCTestCase {
  // 節から解く場合は下の ACL 版を使う。含意グラフが既にあれば、rows の構築を省いて成分番号を求める。
  // 2i は ¬xᵢ、2i+1 は xᵢ。下位ビットの反転で否定を表す。
  private func solve(_ n: Int, _ clauses: [(Int, Int)]) -> [Bool]? {
    var rows = [[Int]](repeating: [], count: 2 * n)
    for (a, b) in clauses {
      rows[a ^ 1].append(b)
      rows[b ^ 1].append(a)
    }
    let id = AdjacencyList(rows).stronglyConnectedComponentIDs()
    return (0..<n).maybeCollect { i -> Bool? in
      let negative = id[2 * i], positive = id[2 * i + 1]
      return negative == positive ? nil : negative < positive
    }
  }

  func testAllTwoVariableFormulas() {
    let pairs = (0..<4).flatMap { a in (a..<4).map { (a, $0) } }
    let assignments = Array([false, true].repeatedPermutations(ofCount: 2))
    let subsets = pairs.reduceSubsets([(Int, Int)]()) { $0 + [$1] }
    for clauses in subsets {
      let valid = assignments.filter { values in
        func holds(_ x: Int) -> Bool { values[x / 2] == (x % 2 == 1) }
        return clauses.allSatisfy { holds($0) || holds($1) }
      }
      var acl = TwoSAT(2)
      for (a, b) in clauses { acl.add_clause(a / 2, a % 2 == 1, b / 2, b % 2 == 1) }
      let possible = acl.satisfiable()
      XCTAssertEqual(possible, !valid.isEmpty)
      if possible { XCTAssertTrue(valid.contains(acl.answer())) }
      let answer = solve(2, clauses)
      XCTAssertEqual(answer == nil, valid.isEmpty)
      if let answer { XCTAssertTrue(valid.contains(answer)) }
    }
  }
}
