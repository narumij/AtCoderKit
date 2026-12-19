@testable import AtCoderLectures
import XCTest

final class WaveletMatrixXORTests: XCTestCase {

  func test_againstSortedXorSlices() {
    var rng = Xorshift(seed: 7)
    for (n, upper) in [(1, 1), (7, 2), (65, 16), (130, 1000), (200, 1 << 20)] {
      let a = (0..<n).map { _ in Int.random(in: 0..<upper, using: &rng) }
      let wm = WaveletMatrix(a)
      for _ in 0..<300 {
        let l = Int.random(in: 0..<n, using: &rng)
        let r = Int.random(in: (l + 1)...n, using: &rng)
        let k = Int.random(in: 0..<(r - l), using: &rng)
        // x は列の値の範囲内と、それより上のビットを含むものの両方を試す
        for x in [0, Int.random(in: 0..<upper, using: &rng), Int.random(in: 0..<(upper << 3), using: &rng)] {
          let sorted = a[l..<r].map { $0 ^ x }.sorted()
          XCTAssertEqual(wm.kthSmallest(l, r, k, xor: x), sorted[k], "n=\(n) [\(l), \(r)) k=\(k) x=\(x)")
        }
      }
    }
  }

  func test_zeroXorMatchesBasic() {
    let a = [5, 3, 8, 3, 0, 7, 7, 1]
    let wm = WaveletMatrix(a)
    for l in 0..<a.count {
      for r in (l + 1)...a.count {
        for k in 0..<(r - l) {
          XCTAssertEqual(wm.kthSmallest(l, r, k, xor: 0), wm.kthSmallest(l, r, k))
        }
      }
    }
  }

  func test_allZerosUsesXorAsIs() {
    // 高さ 0 の木。答えは x そのもの
    let wm = WaveletMatrix([0, 0, 0])
    XCTAssertEqual(wm.kthSmallest(0, 3, 1, xor: 13), 13)
  }
}
