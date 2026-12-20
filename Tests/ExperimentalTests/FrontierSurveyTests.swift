import AlgorithmsExtra
import XCTest

final class FrontierSurveyTests: XCTestCase {
  private struct Moments {
    static let mod = 998244353
    let count, sum, squares: Int

    static func + (a: Self, b: Self) -> Self {
      Self(count: (a.count + b.count) % mod, sum: (a.sum + b.sum) % mod,
           squares: (a.squares + b.squares) % mod)
    }

    var incremented: Self {
      Self(count: count, sum: (sum + count) % Self.mod,
           squares: (squares + 2 * sum + count) % Self.mod)
    }
  }

  // ARC157 C. 段と行から列が決まるので、辞書のキーは行だけで足りる。
  private func score(_ rows: [String]) -> Int {
    let a = rows.map { Array($0.utf8) }
    let h = a.count, w = a[0].count
    let start = Moments(count: 1, sum: 0, squares: 0)
    let layers = (0..<(h+w-2)).frontierReductions([0: start], merging: +) { r, value, t in
      let c = t-r
      func visit(_ i: Int, _ j: Int) -> (Int, Moments) {
        (i, a[r][c] == 89 && a[i][j] == 89 ? value.incremented : value)
      }
      var next: [(Int, Moments)] = []
      if r+1 < h { next.append(visit(r+1, c)) }
      if c+1 < w { next.append(visit(r, c+1)) }
      return next
    }
    return layers.reduce(0) { _, layer in layer[h-1]?.squares ?? 0 }
  }

  private func indexedScore(_ rows: [String]) -> Int {
    let a = rows.map { Array($0.utf8) }
    let h = a.count, w = a[0].count
    var start = [Moments?](repeating: nil, count: h)
    start[0] = Moments(count: 1, sum: 0, squares: 0)
    let layers = (0..<(h+w-2)).frontierReductions(start, merging: +) { r, value, t, emit in
      let c = t-r
      if r+1 < h { emit(r+1, a[r][c] == 89 && a[r+1][c] == 89 ? value.incremented : value) }
      if c+1 < w { emit(r, a[r][c] == 89 && a[r][c+1] == 89 ? value.incremented : value) }
    }
    return layers.reduce(0) { _, layer in layer[h-1]?.squares ?? 0 }
  }

  func testARC157C() {
    XCTAssertEqual(score(["YY", "XY"]), 4)
    XCTAssertEqual(score(["XY", "YY"]), 2)
    XCTAssertEqual(score(Array(repeating: String(repeating: "Y", count: 20), count: 10)), 423787835)
    XCTAssertEqual(score(["Y"]), 0)
    for mask in 0..<512 {
      let a = (0..<9).map { mask & (1 << $0) == 0 ? "X" : "Y" }
      let rows = [0,3,6].map { a[$0...($0+2)].joined() }
      func enumerate(_ i: Int, _ n: Int) -> Int {
        if i == 8 { return n*n }
        func move(_ j: Int) -> Int {
          enumerate(j, n + (a[i] == "Y" && a[j] == "Y" ? 1 : 0))
        }
        return (i < 6 ? move(i+3) : 0) + (i % 3 < 2 ? move(i+1) : 0)
      }
      XCTAssertEqual(score(rows), enumerate(0, 0))
      XCTAssertEqual(indexedScore(rows), enumerate(0, 0))
    }
  }

  // ARC166 B. 各要素に割り当てる条件の最小公倍数をマスク順に準備する。
  private func makeMultiples(_ a: [Int], _ factors: [Int]) -> Int {
    func gcd(_ x: Int, _ y: Int) -> Int { y == 0 ? x : gcd(y, x % y) }
    let lcm = factors.subsetReductions(1) { x, y in x / gcd(x, y) * y }
    let goal = lcm.count - 1
    let layers = a.frontierReductions([0: 0], merging: min) { done, cost, x in
      lcm.indices.lazy.filter { $0 & done == 0 }.map { mask in
        let m = lcm[mask]
        return (done | mask, cost + (m - x % m) % m)
      }
    }
    return layers.reduce(0) { _, layer in layer[goal] ?? 0 }
  }

  func testARC166B() {
    XCTAssertEqual(makeMultiples([8,9,11], [3,4,5]), 2)
    XCTAssertEqual(makeMultiples([14,11,59], [3,4,5]), 1)
    XCTAssertEqual(makeMultiples([1], [2,4,4]), 3)
    XCTAssertEqual(makeMultiples([6,5], [2,3,5]), 0)
  }
}
