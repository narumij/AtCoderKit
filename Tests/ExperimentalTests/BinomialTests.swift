import AtCoder
import XCTest

final class BinomialTests: XCTestCase {

  typealias Mint = modint998244353

  func test_chooseMatchesPascalsTriangle() {
    let limit = 200
    let binomial = Binomial<Mint>(upTo: limit)
    var row: [Mint] = [1]
    for n in 0...limit {
      for k in 0...n {
        XCTAssertEqual(binomial.choose(n, k), row[k], "C(\(n), \(k))")
      }
      row = zip([0] + row, row + [0]).map(+)
    }
  }

  func test_outOfRangeIsZero() {
    let binomial = Binomial<Mint>(upTo: 10)
    XCTAssertEqual(binomial(5, -1), 0)
    XCTAssertEqual(binomial(5, 6), 0)
    XCTAssertEqual(binomial(-1, 0), 0)
    XCTAssertEqual(binomial.permutations(5, 6), 0)
  }

  func test_smallestTable() {
    let binomial = Binomial<Mint>(upTo: 0)
    XCTAssertEqual(binomial.limit, 0)
    XCTAssertEqual(binomial(0, 0), 1)
    XCTAssertEqual(binomial.inverseFactorials, [1])
  }

  func test_factorialsAndInversesMultiplyToOne() {
    let binomial = Binomial<Mint>(upTo: 1000)
    for (f, inv) in zip(binomial.factorials, binomial.inverseFactorials) {
      XCTAssertEqual(f * inv, 1)
    }
  }

  func test_permutationsAndMultichoose() {
    let binomial = Binomial<Mint>(upTo: 20)
    XCTAssertEqual(binomial.permutations(5, 0), 1)
    XCTAssertEqual(binomial.permutations(5, 2), 20)
    XCTAssertEqual(binomial.permutations(5, 5), 120)
    // 3 種類から重複を許して 2 個: {aa, ab, ac, bb, bc, cc}
    XCTAssertEqual(binomial.multichoose(3, 2), 6)
    XCTAssertEqual(binomial.multichoose(0, 0), 1)
    XCTAssertEqual(binomial.multichoose(0, 1), 0)
    XCTAssertEqual(binomial.multichoose(1, 5), 1)
  }

  func test_largeValueAgainstDirectProduct() {
    // C(100000, 50000) を n(n-1)...(n-k+1) / k! で直接求めた値と比べる
    let n = 100_000
    let k = 50_000
    let binomial = Binomial<Mint>(upTo: n)
    var numerator: Mint = 1
    var denominator: Mint = 1
    for i in 0..<k {
      numerator *= Mint(n - i)
      denominator *= Mint(i + 1)
    }
    XCTAssertEqual(binomial(n, k), numerator / denominator)
  }

  func test_otherModulus() {
    let binomial = Binomial<modint1000000007>(upTo: 30)
    XCTAssertEqual(binomial(30, 15).val, 155_117_520)
  }
}
