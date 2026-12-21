import AlgorithmsExtra
import XCTest

final class CollectSurveyTests: XCTestCase {
  // AGC020 B。逆像は空か閉区間。順方向で総当たりして両端も確かめる。
  func testIceRink() {
    for n in 1...5 {
      for a in (2...5).repeatedPermutations(ofCount: n) {
        let interval = a.reversed().maybeReduce(2...2) { range, d -> ClosedRange<Int>? in
          let first = (range.lowerBound + d - 1) / d * d
          let last = range.upperBound / d * d
          return first <= last ? first...(last + d - 1) : nil
        }
        // 1 回に減る人数は 4 人以下。
        let expected = (2...(2 + 4 * n)).filter { x in
          a.reduce(x) { $0 / $1 * $1 } == 2
        }
        XCTAssertEqual(interval.map { Array($0) } ?? [], expected)
      }
    }
  }

  // ARC120 B。対角線ごとの自由度が欲しい場合と、個数だけ欲しい場合。
  func testDiagonalColors() {
    for cells in Array(".RB").repeatedPermutations(ofCount: 6) {
      let groups = Dictionary(grouping: cells.indices) { $0 / 3 + $0 % 3 }
      let colors = groups.values.map { Set($0.map { cells[$0] }).subtracting(["."]) }
      let choices = colors.maybeCollect { $0.count > 1 ? nil : ($0.isEmpty ? 2 : 1) }
      let count = colors.maybeReduce(1) { n, c in
        c.count > 1 ? nil : n * (c.isEmpty ? 2 : 1)
      }
      let expected = Array("RB").repeatedPermutations(ofCount: 4).filter { row in
        cells.indices.allSatisfy { cells[$0] == "." || cells[$0] == row[$0 / 3 + $0 % 3] }
      }.count
      XCTAssertEqual(choices?.reduce(1, *) ?? 0, expected)
      XCTAssertEqual(count ?? 0, expected)
    }
  }

  // ABC367 C。候補が独立なら、状態に列を持たせずに済む。
  func testEnumerateSequences() {
    for limits in (1...3).repeatedPermutations(ofCount: 3) {
      let rows = limits.lazy.flatCollect { 1...$0 }.filter { $0.reduce(0, +) % 3 == 0 }
      var expected = [[Int]]()
      for a in 1...limits[0] {
        for b in 1...limits[1] {
          for c in 1...limits[2] where (a + b + c) % 3 == 0 { expected.append([a, b, c]) }
        }
      }
      XCTAssertEqual(rows, expected)
    }
  }

  // ABC233 C。枝だけを落とす場合と、直積を作ってから各行を検査する場合。
  func testExactProduct() {
    for bags in [[1, 2, 2], [2, 3], [3, 4]].repeatedPermutations(ofCount: 3) {
      let products = bags.productReduce(1, *)
      for target in 1...24 {
        let rows = bags.lazy.flatCollect().filter { row in
          row.maybeReduce(target) { rest, x in rest % x == 0 ? rest / x : nil } == 1
        }
        let leaves = bags.lazy.flatReduce(target) { rest, bag in
          bag.compactMap { x in rest % x == 0 ? rest / x : nil }
        }
        let expected = products.count { $0 == target }
        XCTAssertEqual(rows.count, expected)
        XCTAssertEqual(leaves.filter { $0 == 1 }.count, expected)
      }
    }
  }

  // ABC169 B。後で 0 が来れば、上限を超えた積も 0 になる。
  func testZeroCanRecover() {
    func bounded(_ xs: [Int]) -> Int? {
      xs.maybeReduce(1) { a, b in a > 10 / max(1, b) ? nil : a * b }
    }
    XCTAssertNil(bounded([4, 4, 0]))
    for xs in [0, 2, 4].repeatedPermutations(ofCount: 4) {
      let actual = xs.contains(0) ? 0 : bounded(xs)
      let value = xs.reduce(1, *)
      XCTAssertEqual(actual, value > 10 ? nil : value)
    }
  }

  // ABC489 F の長さ制限だけを抜き出す。失敗した段の後も段番号は必要。
  func testBoundedExpansion() {
    for rule in Array("FL").repeatedPermutations(ofCount: 4) {
      var expanded: [Character] = ["F"]
      var length: Int? = 1
      for _ in 0..<4 {
        expanded = expanded.flatMap { $0 == "F" ? rule : [$0] }
        let previous = length
        length = rule.maybeReduce(0) { acc, ch -> Int? in
          guard let n = ch == "F" ? previous : 1, acc + n <= 9 else { return nil }
          return acc + n
        }
        XCTAssertEqual(length, expanded.count <= 9 ? expanded.count : nil)
      }
    }
  }

  // 転置。値が nil でも、行末を示す外側の nil とは区別する。
  func testColumns() {
    let rows: [[Int?]] = [[nil, 1], [2], [3, 4]]
    var iterators = rows.map { $0.makeIterator() }
    let indices = Array(iterators.indices)
    let first: [Int?]? = indices.maybeCollect { iterators[$0].next() }
    XCTAssertEqual(first, [nil, 2, 3])
    XCTAssertNil(indices.maybeCollect { iterators[$0].next() })
    XCTAssertEqual(iterators[2].next()!, 4)
    XCTAssertEqual(rows.transposed(), [[nil, 2, 3]])
  }
}
