import AtCoderLectures
import XCTest

final class WaveletMatrixTests: XCTestCase {

  func test_againstSortedSlices() {
    var rng = Xorshift(seed: 1)
    // 重複の多い列と、値の幅が広い列。長さは 64 の倍数の前後も含める
    for (n, upper) in [(1, 1), (7, 2), (64, 4), (65, 1000), (130, 5), (200, 1 << 30)] {
      let a = (0..<n).map { _ in Int.random(in: 0..<upper, using: &rng) }
      let wm = WaveletMatrix(a)
      XCTAssertEqual(wm.count, n)
      for _ in 0..<300 {
        let l = Int.random(in: 0..<n, using: &rng)
        let r = Int.random(in: (l + 1)...n, using: &rng)
        let sorted = a[l..<r].sorted()
        let k = Int.random(in: 0..<(r - l), using: &rng)
        XCTAssertEqual(wm.kthSmallest(l, r, k), sorted[k], "n=\(n) [\(l), \(r)) k=\(k)")
        // 区間に現れる値とその前後、範囲外の値も問う
        let x = sorted[Int.random(in: 0..<sorted.count, using: &rng)] + Int.random(in: -1...1, using: &rng)
        for upperBound in [x, -1, 0, upper, Int.max] {
          XCTAssertEqual(
            wm.countLess(l, r, than: upperBound), sorted.count { $0 < upperBound },
            "n=\(n) [\(l), \(r)) < \(upperBound)")
        }
      }
    }
  }

  func testAlignedUpperBounds() {
    let high = 1 << 62
    let values = [0, 1, 7, 8, 8, 9, high - 1, high, Int.max]
    let wm = WaveletMatrix(values)
    for upper in [1, 2, 8, 12, high, high + 8, Int.max] {
      for l in 0...values.count {
        for r in l...values.count {
          XCTAssertEqual(wm.countLess(l, r, than: upper), values[l..<r].count { $0 < upper })
        }
      }
    }
  }

  func test_allZeros() {
    let wm = WaveletMatrix([0, 0, 0])
    XCTAssertEqual(wm.height, 0)
    XCTAssertEqual(wm.kthSmallest(0, 3, 2), 0)
    XCTAssertEqual(wm.countLess(0, 3, than: 1), 3)
    XCTAssertEqual(wm.countLess(0, 3, than: 0), 0)
  }

  func test_emptyRange() {
    let wm = WaveletMatrix([5, 3, 8])
    XCTAssertEqual(wm.countLess(1, 1, than: 100), 0)
  }
}
