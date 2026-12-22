// (claude) 講座: Wavelet Matrix（発展）§3 値に対する XOR 操作
// (claude)   https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_advanced
//
// (claude) 講座との対応
// (claude) - §3【問題 1】: L <= i < R の A_i ⊕ x を昇順に並べたときの k 番目（0 始まり）。
// (claude) - 降り方は基礎の §5.3 の問題 1（WaveletMatrix.swift の kthSmallest）と同じ。
// (claude)   ただし x の 2^h の位が 1 の段では、A_i のそのビットが反転するので、左右の子の役割を入れ替える。
// (claude)   A_i ⊕ x のビットが 0 になるのは、x のビットが 0 なら左の子、1 なら右の子。
// (claude) - 追加のメモリは要らない。基礎のビット列、c0、rank をそのまま使う。
//
// (claude) 講座との違い
// (claude) - 講座は 0 <= x <= 2^H - 1 とする。ここの H（`height`）は列の最大値から決めるので、
// (claude)   問題の H より小さいことがある。A_i < 2^H なので、x の 2^H 以上のビットは
// (claude)   どの A_i ⊕ x でも同じになり、順序に関係しない。そのビットは答えにそのまま足す。

extension WaveletMatrix {

  /// 区間 [L, R) の A_i ⊕ x を昇順に並べたときの k 番目（0 始まり）の値。
  /// 0 <= k < R - L、x >= 0 であること。x = 0 なら `kthSmallest(_:_:_:)` と同じ。
  @inlinable
  public func kthSmallest(_ l: Int, _ r: Int, _ k: Int, xor x: Int) -> Int {
    precondition(0 <= l && l <= r && r <= count && 0 <= k && k < r - l && x >= 0)
    var (l, r, k) = (l, r, k)
    // (claude) x の 2^H 以上のビットは、どの A_i ⊕ x でも同じ
    var value = (x >> height) << height
    for h in stride(from: height &- 1, through: 0, by: -1) {
      let (a1, b1) = (rank(h, l), rank(h, r))
      let (a0, b0) = (l &- a1, r &- b1)
      let left = (a0, b0)
      let right = (c0[h] &+ a1, c0[h] &+ b1)
      // (claude) A_i ⊕ x のこのビットが 0 になる側（小さい側）と 1 になる側
      let (zero, one) = x >> h & 1 == 0 ? (left, right) : (right, left)
      if k < zero.1 &- zero.0 {
        (l, r) = zero
      } else {
        k &-= zero.1 &- zero.0
        value |= 1 << h
        (l, r) = one
      }
    }
    return value
  }
}
