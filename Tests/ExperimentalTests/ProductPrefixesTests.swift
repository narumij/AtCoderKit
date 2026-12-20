import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ProductPrefixesTests: XCTestCase {
  func testEveryLowerBox() {
    for shape in [[], [1], [5], [2, 3], [3, 1, 4], [2, 3, 2, 5]] {
      let a = Array(1...shape.reduce(1, *))
      let points = Array(shape.map { 0..<$0 }.cartesianProduct())
      let ranks = rankedProduct(shape)!
      XCTAssertEqual(points.count, a.count)
      var result = a
      result.formProductPrefixes(shape: shape, +)
      for i in a.indices {
        XCTAssertEqual(points[i], ranks.unrank(i))
        let lower = a.indices.filter { j in
          shape.indices.allSatisfy { k in
            points[j][k] <= points[i][k]
          }
        }
        XCTAssertEqual(result[i], lower.map { a[$0] }.reduce(0, +))
      }
    }
  }

  func testARC100E() {
    func solve(_ a: [Int]) -> [Int] {
      var best = a.map { ($0, 0) }
      best.formProductPrefixes(shape: Array(repeating: 2, count: a.count.trailingZeroBitCount)) { x, y in
        (max(x.0, y.0), max(x.1, y.1, min(x.0, y.0)))
      }
      return Array(best.dropFirst().map { $0 + $1 }.reductions(0, max).dropFirst())
    }
    XCTAssertEqual(solve([1, 2, 3, 1]), [3, 4, 5])
    XCTAssertEqual(solve([10, 71, 84, 33, 6, 47, 23, 25]), [81, 94, 155, 155, 155, 155, 155])
    for n in 1...7 {
      let a = (0..<(1 << n)).map { ($0 * 77) % 31 + 1 }
      let result = solve(a)
      var exact = Array(repeating: 0, count: a.count)
      for i in a.indices {
        for j in 0..<i { exact[i | j] = max(exact[i | j], a[i] + a[j]) }
      }
      XCTAssertEqual(result, Array(exact.reductions(0, max).dropFirst(2)))
    }
  }

  func testARC136D() {
    func solve(_ a: [Int], digits: Int) -> Int {
      let shape = Array(repeating: 10, count: digits)
      let size = shape.reduce(1, *)
      var counts = Array(repeating: 0, count: size)
      for x in a { counts[x] += 1 }
      counts.formProductPrefixes(shape: shape, +)
      var pairs = 0
      for x in a {
        pairs += counts[size - 1 - x]
        var d = x
        while d > 0 && d % 10 < 5 { d /= 10 }
        if d == 0 { pairs -= 1 }
      }
      return pairs / 2
    }
    XCTAssertEqual(solve([4, 8, 12, 90], digits: 6), 3)
    let a = Array(0...99) + [0, 0, 44, 55, 99]
    let expected = a.combinations(ofCount: 2).count { p in
      p[0] % 10 + p[1] % 10 < 10 && p[0] / 10 + p[1] / 10 < 10
    }
    XCTAssertEqual(solve(a, digits: 2), expected)
  }
}
