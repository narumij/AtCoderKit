import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class EnumerationPrefixTests: XCTestCase {
  // 列挙器が出した位置列をそのまま使い、直前の列と共通する先頭部分だけを再利用する。
  private func fold<Rows: Sequence>(
    _ rows: Rows, values: [Int]
  ) -> (results: [Int], calls: Int) where Rows.Element == [Int] {
    var previous = [Int]()
    var stack = [0]
    var results = [Int]()
    var calls = 0
    for row in rows {
      let shared = zip(previous, row).prefix { $0 == $1 }.count
      stack.removeLast(previous.count - shared)
      for i in row.dropFirst(shared) {
        stack.append(stack.last! * 10 + values[i])
        calls += 1
      }
      results.append(stack.last!)
      previous = row
    }
    return (results, calls)
  }

  func testPositionAndValuePrefixes() {
    for n in 0...5 {
      let a = (0..<n).map { $0 % 3 + 1 }
      let first = a.map { a.firstIndex(of: $0)! }
      for k in 0...n {
        var calls = 0
        func append(_ x: Int, _ y: Int) -> Int {
          calls += 1
          return x * 10 + y
        }
        let combinations = fold(a.indices.combinations(ofCount: k), values: a)
        XCTAssertEqual(Array(a.combinationReduce(ofCount: k, 0, append)), combinations.results)
        XCTAssertEqual(calls, combinations.calls)

        calls = 0
        let permutations = fold(a.indices.permutations(ofCount: k), values: a)
        XCTAssertEqual(Array(a.permutationReduce(ofCount: k, 0, append)), permutations.results)
        XCTAssertEqual(calls, permutations.calls)

        calls = 0
        let unique = fold(first.uniquePermutations(ofCount: k), values: a)
        XCTAssertEqual(Array(a.uniquePermutationReduce(ofCount: k, 0, append)), unique.results)
        XCTAssertEqual(calls, unique.calls)
      }
    }
  }

  func testProductWithAndWithoutAnEmptyAxis() {
    let values = [1, 2, 3, 4]
    for axes in [[[0, 1], [2, 3]], [[0, 1], [], [2, 3]]] {
      let reference = fold(axes.cartesianProduct(), values: values)
      var calls = 0
      let result = axes.productReduce(0) { x, i in
        calls += 1
        return x * 10 + values[i]
      }
      XCTAssertEqual(result, reference.results)
      if axes.contains(where: { $0.isEmpty }) {
        XCTAssertEqual(reference.calls, 0)
        XCTAssertEqual(calls, 2)
      } else {
        XCTAssertEqual(calls, reference.calls)
      }
    }
  }

  func testBitMaskOrderRevisitsPrefixes() {
    let a = [1, 2, 3]
    let rows = (0..<8).map { mask in a.indices.filter { mask & (1 << $0) != 0 } }
    let reference = fold(rows, values: a)
    var calls = 0
    let result = a.subsetReduce(0) { x, y in
      calls += 1
      return x * 10 + y
    }
    XCTAssertEqual(result, reference.results)
    XCTAssertEqual(reference.calls, 12)
    XCTAssertEqual(calls, 7)
  }
}
