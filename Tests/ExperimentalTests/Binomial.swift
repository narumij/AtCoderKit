import Algorithms
import AtCoder

/// 階乗とその逆元を O(n) で前計算し、二項係数などを O(1) で求める。
/// 法は素数で、前計算する上限より大きいこと（998244353 や 10^9 + 7 を想定）。
public struct Binomial<Mint: modint_base> {
  // 逆元を 1 つずつ求めると O(n log mod) かかる。
  // n! の逆元だけを pow で求め、(k - 1)!⁻¹ = k!⁻¹ × k で後ろから埋めると全体で O(n) になる。
  public let factorials: [Mint]
  public let inverseFactorials: [Mint]

  /// 0! から n! までを前計算する。
  public init(upTo n: Int) {
    precondition(n >= 0)
    factorials = (1..<(n + 1)).reductions(Mint(1)) { $0 * Mint($1) }
    inverseFactorials = (1..<(n + 1)).reversed()
      .reductions(factorials[n].inv) { $0 * Mint($1) }
      .reversed()
  }

  /// 前計算した上限。
  public var limit: Int { factorials.count - 1 }

  /// n 個から k 個を選ぶ組合せの数 nCk。範囲外は 0。n は `limit` 以下であること。
  public func choose(_ n: Int, _ k: Int) -> Mint {
    guard 0 <= k, k <= n else { return 0 }
    return factorials[n] * inverseFactorials[k] * inverseFactorials[n - k]
  }

  /// `choose(n, k)` と同じ。
  public func callAsFunction(_ n: Int, _ k: Int) -> Mint {
    choose(n, k)
  }

  /// n 個から k 個を選んで並べる順列の数 nPk。範囲外は 0。
  public func permutations(_ n: Int, _ k: Int) -> Mint {
    guard 0 <= k, k <= n else { return 0 }
    return factorials[n] * inverseFactorials[n - k]
  }

  /// n 種類から重複を許して k 個を選ぶ重複組合せの数 nHk = (n + k - 1)Ck。
  /// 前計算の上限は n + k - 1 以上が必要。
  public func multichoose(_ n: Int, _ k: Int) -> Mint {
    if n == 0 && k == 0 { return 1 }
    return choose(n + k - 1, k)
  }
}
