import AtCoder
import XCTest

final class SubsetZetaMobiusTests: XCTestCase {

  private func randomArray(_ n: Int, _ rng: inout Xorshift) -> [Int] {
    (0..<(1 << n)).map { _ in Int.random(in: -50...50, using: &rng) }
  }

  func test_subsetZetaMatchesDefinition() {
    // §3 の定義どおり、T の部分集合 S を全部調べた和と比べる
    var rng = Xorshift(seed: 21)
    for n in 0...7 {
      let a = randomArray(n, &rng)
      var z = a
      subsetZeta(&z)
      for t in a.indices {
        let expected = a.indices.filter { $0 & t == $0 }.reduce(0) { $0 + a[$1] }
        XCTAssertEqual(z[t], expected, "n=\(n) T=\(t)")
      }
    }
  }

  func test_supersetZetaMatchesDefinition() {
    // §5 の定義どおり、T の上位集合 S を全部調べた和と比べる
    var rng = Xorshift(seed: 22)
    for n in 0...7 {
      let a = randomArray(n, &rng)
      var z = a
      supersetZeta(&z)
      for t in a.indices {
        let expected = a.indices.filter { $0 & t == t }.reduce(0) { $0 + a[$1] }
        XCTAssertEqual(z[t], expected, "n=\(n) T=\(t)")
      }
    }
  }

  func test_mobiusInvertsZeta() {
    // §4 メビウス変換はゼータ変換の逆。どちらの順に掛けても元に戻る
    var rng = Xorshift(seed: 23)
    for n in 0...8 {
      let a = randomArray(n, &rng)
      var x = a
      subsetZeta(&x)
      subsetMobius(&x)
      XCTAssertEqual(x, a, "subset ζ→μ n=\(n)")
      x = a
      subsetMobius(&x)
      subsetZeta(&x)
      XCTAssertEqual(x, a, "subset μ→ζ n=\(n)")
      x = a
      supersetZeta(&x)
      supersetMobius(&x)
      XCTAssertEqual(x, a, "superset ζ→μ n=\(n)")
    }
  }

  func test_subsetMobiusMatchesInclusionExclusion() {
    // §4.1 包除原理の式 A_S = Σ_{T ⊆ S} (-1)^{|S|-|T|} B_T と比べる
    var rng = Xorshift(seed: 24)
    for n in 0...6 {
      let b = randomArray(n, &rng)
      var m = b
      subsetMobius(&m)
      for s in b.indices {
        let expected = b.indices.filter { $0 & s == $0 }.reduce(0) {
          $0 + ((s ^ $1).nonzeroBitCount.isMultiple(of: 2) ? b[$1] : -b[$1])
        }
        XCTAssertEqual(m[s], expected, "n=\(n) S=\(s)")
      }
    }
  }

  func test_zetaWithCommutativeMonoid() {
    // §7 ゼータ変換は可換モノイドで成り立つ。max で部分集合の最大値を求める
    var rng = Xorshift(seed: 25)
    for n in 0...7 {
      let a = randomArray(n, &rng)
      var z = a
      subsetZeta(&z, max)
      for t in a.indices {
        XCTAssertEqual(z[t], a.indices.filter { $0 & t == $0 }.map { a[$0] }.max(), "n=\(n) T=\(t)")
      }
    }
  }

  func test_convolutionsMatchDefinition() {
    // §6 の定義どおり、全ての組 (S, T) を調べた結果と比べる。ACL の modint でも確かめる
    var rng = Xorshift(seed: 26)
    for n in 0...6 {
      let a = randomArray(n, &rng)
      let b = randomArray(n, &rng)
      var or = [Int](repeating: 0, count: a.count)
      var and = [Int](repeating: 0, count: a.count)
      for s in a.indices {
        for t in b.indices {
          or[s | t] += a[s] * b[t]
          and[s & t] += a[s] * b[t]
        }
      }
      XCTAssertEqual(orConvolution(a, b), or, "OR n=\(n)")
      XCTAssertEqual(andConvolution(a, b), and, "AND n=\(n)")

      let ma = a.map { modint998244353($0) }
      let mb = b.map { modint998244353($0) }
      XCTAssertEqual(orConvolution(ma, mb), or.map { modint998244353($0) }, "OR mod n=\(n)")
      XCTAssertEqual(andConvolution(ma, mb), and.map { modint998244353($0) }, "AND mod n=\(n)")
    }
  }
}
