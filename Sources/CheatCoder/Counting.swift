import Sugar

// 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。
// count(where:)・count(_:) は Miscellaneous にある。

public extension Sequence {
  /// 条件を満たす個数。filter で配列を作らずに数える。Miscellaneous の count(where:)。
  ///
  ///     [3, 1, 4, 1, 5].count { $0 > 2 }  // 3
  @available(*, deprecated, renamed: "count(where:)")
  func 条件を満たす個数(where predicate: (Element) -> Bool) -> Int {
    count(where: predicate)
  }
}

public extension Sequence where Element: Equatable {
  /// 指定した値の出現回数。Miscellaneous の count(_:)。全種類まとめて数えるなら `frequencies()`。
  ///
  ///     [3, 1, 4, 1, 5].count(1)  // 2
  @available(*, deprecated, renamed: "count(_:)")
  func 出現回数(_ element: Element) -> Int {
    count(element)
  }
}

public extension Sequence where Element: Hashable {
  // AlgorithmsExtra への移管候補。
  /// Returns a dictionary mapping each distinct element to its occurrence count.
  ///
  /// Counts elements in one pass without storing a separate array for each key.
  /// Use `positions()` on a collection if you also need the indices.
  ///
  ///     "banana".frequencies()  // ["b": 1, "a": 3, "n": 2]
  ///
  /// - Complexity: Expected O(n) time and O(k) space for n elements and k distinct keys.
  func frequencies() -> [Element: Int] {
    reduce(into: [:]) { counts, x in counts[x, default: 0] += 1 }
  }

  /// 値ごとの出現回数を辞書にまとめる。離れて出てくる同じ値も合算する。
  ///
  /// 一度も出てこない値を 0 回として扱うには、辞書の添字に `default: 0` を指定する。
  /// 出現した位置も必要なら `出現位置表()` を使う。
  ///
  ///     let f = "banana".頻度表()
  ///     f["a", default: 0]  // 3
  ///     f["z", default: 0]  // 0
  @available(*, deprecated, renamed: "frequencies()")
  func 頻度表() -> [Element: Int] {
    frequencies()
  }
}

public extension BidirectionalCollection where Element: Equatable {
  /// 回文判定。逆順と要素ごとに比べる。reversed() は配列を作らない。
  ///
  ///     "level".isPalindrome()  // true
  func isPalindrome() -> Bool {
    elementsEqual(reversed())
  }

  /// 回文判定。使い方は `isPalindrome()` を参照。
  @available(*, deprecated, renamed: "isPalindrome()")
  func 回文判定() -> Bool {
    isPalindrome()
  }
}
