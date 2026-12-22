// (claude) 実装が Tests/AtCoderLecturesTests/Counting/Candidates にあるもの。CheatCoder からは参照できないので、補完で見つけるための目印だけ置く。
// (claude) 呼ぶと停止する。使うときは置き場所のファイルを提出コードに写す。

/// 素数を法とする二項係数の計算例
///
/// 二項式 (x + y)ⁿ を展開したとき、n 個の因子から y を選ぶ k 個の位置の決め方が各項の係数となる。
/// (x + y)³ = x³ + 3x²y + 3xy² + y³ の x²y の係数は、3 個から 1 個を選ぶ組合せの数 3 に等しい。
/// 法 p が上限 n より大きい素数なら、各階乗の逆元を掛けて割り算を表せる。
/// この関数は実装先の案内専用で、呼び出すと停止する。実装は Tests/AtCoderLecturesTests/Counting/Candidates/Binomial.swift にある。
///
/// ```swift
/// let binom = Binomial<mint>(upTo: n)
/// binom(n, k)
/// ```
@available(*, deprecated, message: "Binomial(upTo:)")
func 二項係数() -> Never {
  fatalError("Tests/AtCoderLecturesTests/Counting/Candidates/Binomial.swift")
}
