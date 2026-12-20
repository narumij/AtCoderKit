@testable import CheatCoder
import XCTest

final class SubmaskSurveyTests: XCTestCase {
  // ARC205 E. 上位の上位集合へ書き込み、下位の部分集合から読む。
  private func products(_ a: [Int], bits: Int, split: Int) -> [Int] {
    let mod = 998244353
    let low = (1 << split) - 1
    let high = ((1 << bits) - 1) ^ low
    var table = Array(repeating: 1, count: 1 << bits)
    return a.map { x in
      for extra in (high & ~x).submasks() {
        let j = x | extra
        table[j] = table[j] * x % mod
      }
      var result = 1
      for part in (x & low).submasks() {
        result = result * table[(x & high) | part] % mod
      }
      return result
    }
  }

  func testARC205E() {
    XCTAssertEqual(products([1,2,3,5], bits: 20, split: 10), [1,2,6,5])
    XCTAssertEqual(products([3,1,4,1,5,9,2,6,5], bits: 20, split: 10), [3,1,4,1,20,9,2,48,100])
    let a = (0..<128).map { ($0 * 37 + 11) & 63 }
    let expected = a.indices.map { i in
      a[...i].filter { ($0 | a[i]) == a[i] }.reduce(1) { $0 * $1 % 998244353 }
    }
    for split in 0...6 { XCTAssertEqual(products(a, bits: 6, split: split), expected) }
  }
}
