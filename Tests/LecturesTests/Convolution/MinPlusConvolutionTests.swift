import XCTest

final class MinPlusConvolutionTests: XCTestCase {

  /// §4.1 定義どおり、全ての組 (i, j) を調べる
  private func naive(_ a: [Int], _ b: [Int]) -> [Int] {
    var c = [Int](repeating: .max, count: a.count + b.count - 1)
    for i in a.indices {
      for j in b.indices {
        c[i + j] = min(c[i + j], a[i] + b[j])
      }
    }
    return c
  }

  /// 初項と、昇順に並べた階差から、下に凸な列を作る
  private func randomConvex(_ count: Int, _ rng: inout Xorshift) -> [Int] {
    let diffs = (0..<(count - 1)).map { _ in Int.random(in: -20...20, using: &rng) }.sorted()
    var a = [Int.random(in: -50...50, using: &rng)]
    for d in diffs { a.append(a[a.count - 1] + d) }
    return a
  }

  private func isConvex(_ a: [Int]) -> Bool {
    let d = zip(a.dropFirst(), a).map { $0 - $1 }
    return zip(d, d.dropFirst()).allSatisfy { $0 <= $1 }
  }

  func test_lectureFigureExample() {
    // §4.2 の図の例
    XCTAssertEqual(minPlusConvolutionConvex([2, 0, 0, 1, 2], [0, 0, 1, 3]), [2, 0, 0, 0, 1, 2, 3, 5])
  }

  func test_randomConvexAgainstNaive() {
    // 長さ 1（階差が空）と、同じ階差が両方に現れる場合を含める
    var rng = Xorshift(seed: 31)
    for _ in 0..<500 {
      let a = randomConvex(Int.random(in: 1...12, using: &rng), &rng)
      let b = randomConvex(Int.random(in: 1...12, using: &rng), &rng)
      let c = minPlusConvolutionConvex(a, b)
      XCTAssertEqual(c, naive(a, b), "a=\(a) b=\(b)")
      // 定理 3: 結果も下に凸
      XCTAssertTrue(isConvex(c))
    }
  }

  func test_chooseKSmallestByRepeatedConvolution() {
    // §5 問題 4: ちょうど k 個選んだ総和の最小値。dp の更新は (0, x) との畳み込み。
    // 昇順に並べた累積和と一致する
    var rng = Xorshift(seed: 32)
    for n in [1, 2, 5, 20] {
      let xs = (0..<n).map { _ in Int.random(in: -30...30, using: &rng) }
      var dp = [0]
      for x in xs {
        dp = minPlusConvolutionConvex(dp, [0, x])
      }
      var expected = [0]
      for x in xs.sorted() { expected.append(expected[expected.count - 1] + x) }
      XCTAssertEqual(dp, expected, "xs=\(xs)")
    }
  }
}
