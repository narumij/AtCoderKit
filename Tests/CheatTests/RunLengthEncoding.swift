import AtCoderKit

extension Collection where Element: Equatable {
  /// ランレングス圧縮（連長圧縮、RLE）で、同じ値が連続する区間ごとに値と長さを返す。
  ///
  /// Swift Algorithms の `chunked(on:)` に要素自身をキーとして渡すと、
  /// 値と、その値が連続する部分列の組が得られる。部分列の `count` が連続回数になる。
  ///
  ///     let a = [1, 1, 3, 2, 2, 1]
  ///     a.runLengthEncoded()  // [(1, 2), (3, 1), (2, 2), (1, 1)]
  ///     a.chunked(on: { $0 }).map { ($0.0, $0.1.count) }  // 同じ結果
  ///
  /// - SeeAlso: [ABC019 B - 高橋くんと文字列圧縮](https://atcoder.jp/contests/abc019/tasks/abc019_2)
  func runLengthEncoded() -> [(value: Element, count: Int)] {
    chunked(on: { $0 }).map { ($0.0, $0.1.count) }
  }

  // 日本語の競プロ用語からメソッドを探し、使いながら英語名を覚えられるように、
  // あえて日本語名を非推奨にして、コンパイラに英語名への置き換えを提案させる。
  /// ランレングス圧縮（連長圧縮、RLE）。使い方は ``runLengthEncoded()`` を参照。
  @available(*, deprecated, renamed: "runLengthEncoded()")
  func ランレングス圧縮() -> [(value: Element, count: Int)] {
    runLengthEncoded()
  }
}
