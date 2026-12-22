import Algorithms

public extension Collection where Element: Equatable {
  // (astra) AlgorithmsExtra への移管候補。
  /// Returns the value and length of each maximal run of equal elements, in order.
  ///
  /// The same value can appear in several runs. An empty collection yields no runs.
  ///
  ///     let a = [1, 1, 3, 2, 2, 1]
  ///     a.runLengthEncoded()  // [(1, 2), (3, 1), (2, 2), (1, 1)]
  ///
  /// - Complexity: O(n) time for n elements, assuming constant-time equality.
  func runLengthEncoded() -> [(value: Element, count: Int)] {
    chunked(on: { $0 }).map { ($0.0, $0.1.count) }
  }

  // (astra) 日本語の競プロ用語からメソッドを探し、使いながら英語名を覚えられるように、
  // (astra) あえて日本語名を非推奨にして、コンパイラに英語名への置き換えを提案させる。
  /// ランレングス圧縮（連長圧縮、RLE）で、同じ値が連続する区間を値と長さの組にまとめる。
  ///
  /// 同じ値でも、途中に別の値があれば別の区間になる。列全体の出現回数は `頻度表()` で求める。
  ///
  ///     let a = [1, 1, 3, 2, 2, 1]
  ///     a.ランレングス圧縮()  // [(1, 2), (3, 1), (2, 2), (1, 1)]
  ///     a.chunked(on: { $0 }).map { ($0.0, $0.1.count) }  // 同じ結果
  ///
  /// - SeeAlso: [ABC019 B - 高橋くんと文字列圧縮](https://atcoder.jp/contests/abc019/tasks/abc019_2)
  @available(*, deprecated, renamed: "runLengthEncoded()")
  func ランレングス圧縮() -> [(value: Element, count: Int)] {
    runLengthEncoded()
  }
}
