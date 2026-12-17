// 講座: ゼータ変換・メビウス変換（部分集合関係）
//   https://info.atcoder.jp/entry/algorithm_lectures/subset_zeta_mobius
//
// 講座との対応
// - 集合 {0, ..., n-1} の部分集合 T をビットマスク T（0 <= T < 2^n）で表す。列の長さは 2^n。
// - §3 部分集合のゼータ変換  B_T = Σ_{S ⊆ T} A_S
// - §4 部分集合のメビウス変換（§3 の逆変換）
// - §5 上位集合のゼータ変換  B_T = Σ_{S ⊇ T} A_S と、その逆変換
// - §6 OR 畳み込み  C_U = Σ_{S ∪ T = U} A_S B_T、AND 畳み込み  C_U = Σ_{S ∩ T = U} A_S B_T
//   どちらも「両方をゼータ変換 → 添字ごとに積 → メビウス変換」。OR は部分集合版、AND は上位集合版を使う。
// - §7 一般化: ゼータ変換は可換モノイド、メビウス変換は可換群、畳み込みは環で成り立つ。
//   ここでは演算を引数で受け取る版と、+ と - を使う版（AdditiveArithmetic）を用意した。
//   畳み込みは Numeric（ACL の modint も含む）で書いた。
//
// ループの形（§3.4）
// - ビット i ごとに、i ビット目が 0 の T と、それに 2^i を足した T + 2^i の組だけを回す。
//   長さ 2^(i+1) の区間ごとに、前半 [l, l + 2^i) と後半 [l + 2^i, l + 2^(i+1)) を対応させる。
//   講座 §6.3 の実装例（https://judge.yosupo.jp/submission/354822）と同じ回し方。
// - 部分集合版は後半に前半を足し込み（A[T + 2^i] += A[T]）、上位集合版は前半に後半を足し込む（A[T] += A[T + 2^i]）。
// - メビウス変換は足し込みを引き算にしたもの。講座 §4.2 のとおり、ビットの順序を逆にする必要はない。

/// 長さ 2^n の列で、i ビット目が 0 の添字 T と T + 2^i の組をすべて body に渡す（§3.4）。
@inlinable
func forEachBitPair(count: Int, _ body: (_ zero: Int, _ one: Int) -> Void) {
  precondition(count > 0 && count & (count - 1) == 0, "長さは 2 のべき乗であること")
  var b = 1
  while b < count {
    for l in stride(from: 0, to: count, by: 2 * b) {
      for t in l..<(l + b) {
        body(t, t + b)
      }
    }
    b <<= 1
  }
}

// MARK: - 部分集合（§3、§4）

/// 部分集合のゼータ変換。a[T] を Π_{S ⊆ T} a[S] に置き換える。
///
/// `op` は可換モノイドの演算であること（講座 §7）。a.count は 2 のべき乗。
@inlinable
public func subsetZeta<S>(_ a: inout [S], _ op: (S, S) -> S) {
  forEachBitPair(count: a.count) { zero, one in
    a[one] = op(a[one], a[zero])
  }
}

/// 部分集合のメビウス変換。`subsetZeta` の逆変換。
///
/// `subtract(x, y)` は可換群での x · y⁻¹ であること（講座 §7）。a.count は 2 のべき乗。
@inlinable
public func subsetMobius<S>(_ a: inout [S], _ subtract: (S, S) -> S) {
  forEachBitPair(count: a.count) { zero, one in
    a[one] = subtract(a[one], a[zero])
  }
}

/// 和による部分集合のゼータ変換。a[T] を Σ_{S ⊆ T} a[S] に置き換える。
@inlinable
public func subsetZeta<S: AdditiveArithmetic>(_ a: inout [S]) {
  subsetZeta(&a, +)
}

/// 和による部分集合のメビウス変換。`subsetZeta(_:)` の逆変換。
@inlinable
public func subsetMobius<S: AdditiveArithmetic>(_ a: inout [S]) {
  subsetMobius(&a, -)
}

// MARK: - 上位集合（§5）

/// 上位集合のゼータ変換。a[T] を Π_{S ⊇ T} a[S] に置き換える。
///
/// `op` は可換モノイドの演算であること。a.count は 2 のべき乗。
@inlinable
public func supersetZeta<S>(_ a: inout [S], _ op: (S, S) -> S) {
  forEachBitPair(count: a.count) { zero, one in
    a[zero] = op(a[zero], a[one])
  }
}

/// 上位集合のメビウス変換。`supersetZeta` の逆変換。
///
/// `subtract(x, y)` は可換群での x · y⁻¹ であること。a.count は 2 のべき乗。
@inlinable
public func supersetMobius<S>(_ a: inout [S], _ subtract: (S, S) -> S) {
  forEachBitPair(count: a.count) { zero, one in
    a[zero] = subtract(a[zero], a[one])
  }
}

/// 和による上位集合のゼータ変換。a[T] を Σ_{S ⊇ T} a[S] に置き換える。
@inlinable
public func supersetZeta<S: AdditiveArithmetic>(_ a: inout [S]) {
  supersetZeta(&a, +)
}

/// 和による上位集合のメビウス変換。`supersetZeta(_:)` の逆変換。
@inlinable
public func supersetMobius<S: AdditiveArithmetic>(_ a: inout [S]) {
  supersetMobius(&a, -)
}

// MARK: - 畳み込み（§6）

/// OR 畳み込み。c[U] = Σ_{S ∪ T = U} a[S] · b[T]。
///
/// a と b は同じ長さ 2^n であること（講座 §6.1）。
@inlinable
public func orConvolution<S: Numeric>(_ a: [S], _ b: [S]) -> [S] {
  precondition(a.count == b.count)
  var (za, zb) = (a, b)
  subsetZeta(&za)
  subsetZeta(&zb)
  // D_U = Σ_{S ∪ T ⊆ U} a[S] b[T] = (ζa)[U] · (ζb)[U]。C は D のメビウス変換
  var d = zip(za, zb).map { $0 * $1 }
  subsetMobius(&d)
  return d
}

/// AND 畳み込み。c[U] = Σ_{S ∩ T = U} a[S] · b[T]。
///
/// a と b は同じ長さ 2^n であること（講座 §6.2）。
@inlinable
public func andConvolution<S: Numeric>(_ a: [S], _ b: [S]) -> [S] {
  precondition(a.count == b.count)
  var (za, zb) = (a, b)
  supersetZeta(&za)
  supersetZeta(&zb)
  // D_U = Σ_{S ∩ T ⊇ U} a[S] b[T] = (ζa)[U] · (ζb)[U]。C は D の上位集合メビウス変換
  var d = zip(za, zb).map { $0 * $1 }
  supersetMobius(&d)
  return d
}
