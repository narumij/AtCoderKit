import Algorithms

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

public extension Sequence where Element: Equatable {
  // (astra) AlgorithmsExtra への移管候補。
  /// 最長共通部分列の長さ（鉄則本 A20）。間の要素を飛ばしてもよい。
  /// reduce で前の行を受け取り、reductions で左隣を参照しながら次の行を作る。
  ///
  ///     "abcde".lcsLength("ace")  // 3
  func lcsLength(_ other: some Sequence<Element>) -> Int {
    let t = Array(other)
    let last = reduce(Array(repeating: 0, count: t.count + 1)) { prev, ch in
      t.indices.reductions(0) { left, j in
        ch == t[j] ? prev[j] + 1 : Swift.max(prev[j + 1], left)
      }
    }
    return last[t.count]
  }

  @available(*, deprecated, renamed: "lcsLength(_:)")
  func 最長共通部分列の長さ(_ other: some Sequence<Element>) -> Int {
    lcsLength(other)
  }

  // (astra) AlgorithmsExtra への移管候補。
  /// 編集距離（鉄則本 B20）。挿入・削除・置換を各 1 回と数え、最小の操作回数を返す。
  /// reductions の初期値は、ここまでの要素をすべて削除する回数。
  ///
  ///     "kitten".editDistance(to: "sitting")  // 3
  func editDistance(to other: some Sequence<Element>) -> Int {
    let t = Array(other)
    let last = reduce(Array(0...t.count)) { prev, ch in
      t.indices.reductions(prev[0] + 1) { left, j in
        Swift.min(prev[j + 1] + 1, left + 1, prev[j] + (ch == t[j] ? 0 : 1))
      }
    }
    return last[t.count]
  }

  @available(*, deprecated, renamed: "editDistance(to:)")
  func 編集距離(to other: some Sequence<Element>) -> Int {
    editDistance(to: other)
  }
}
