import AtCoderAdditionals

/// バイト列を O(n) で前処理し、連続部分列のハッシュを O(1) で求める。
/// UTF-8 の添字はバイト単位。ハッシュが一致しても衝突の可能性がある。
///
///     let h = ローリングハッシュ("abracadabra".utf8)
///     h[..<4] == h[7...]  // true
@available(*, deprecated, renamed: "RollingHash")
public typealias ローリングハッシュ = RollingHash
