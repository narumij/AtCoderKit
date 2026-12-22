import Algorithms

/// バイト列を O(n) で前処理し、連続部分列のハッシュを O(1) で求める。
/// 基数はプロセス内で共通。ハッシュが一致しても衝突の可能性がある。
public struct RollingHash {
  // (astra) 法の候補            | 特徴
  // (astra) 10^9 + 7           | 約 30 ビット。大量に比較すると衝突が気になる。
  // (astra) 998244353          | 同じく約 30 ビット。
  // (astra) 2^64               | オーバーフローを使えるが、意図的に衝突を作れる。
  // (astra) 2^61 - 1           | 大きな素数で、剰余の計算も簡単になる。
  // (astra) 異なる素数で二重化 | 独立な基数で衝突の確率をさらに下げられるが、計算と記憶領域が増える。
  //
  // (astra) なぜ 2^61 - 1 なのか
  // (astra) メルセンヌ素数 p = 2^61 - 1 とランダムな基数を組み合わせて衝突の確率を抑える。
  // (astra) 2^61 ≡ 1 (mod p) なので、上位部分と下位 61 ビットを足しても剰余は変わらない。
  // (astra) reduce に渡す値は p² 未満なので、和から p を引くのは高々 1 回で済む。
  // (astra) 積は UInt128 に収まるため乗算を分割していない。
  // (astra) 参考 https://qiita.com/keymoon/items/11fac5627672a6d6a9f6
  private static let modulus = (UInt64(1) << 61) - 1

  static let base = UInt64.random(in: 257..<(modulus - 1))

  private let prefix: [UInt64]
  private let powers: [UInt64]

  public init(_ bytes: some Sequence<UInt8>) {
    prefix = bytes.reductions(UInt64(0)) { hash, byte in
      Self.reduce(UInt128(hash) * UInt128(Self.base) + UInt128(byte) + 1)
    }
    powers = prefix.indices.dropFirst().reductions(UInt64(1)) { power, _ in
      Self.reduce(UInt128(power) * UInt128(Self.base))
    }
  }

  public var count: Int { prefix.count - 1 }

  /// 入力の先頭を 0 とするバイト単位の半開区間。
  public subscript(_ range: Range<Int>) -> UInt64 {
    let offset = Self.reduce(UInt128(prefix[range.lowerBound]) * UInt128(powers[range.count]))
    let value = prefix[range.upperBound] + Self.modulus - offset
    return value >= Self.modulus ? value - Self.modulus : value
  }

  public subscript(_ bounds: some RangeExpression<Int>) -> UInt64 {
    self[bounds.relative(to: 0..<count)]
  }

  public subscript(_: UnboundedRange) -> UInt64 {
    prefix[count]
  }

  private static func reduce(_ value: UInt128) -> UInt64 {
    let sum = UInt64(value >> 61) + (UInt64(truncatingIfNeeded: value) & modulus)
    return sum >= modulus ? sum - modulus : sum
  }
}
