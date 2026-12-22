import AtCoderKit

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

public extension Collection where Index == Int, Element: Comparable {
  /// 昇順の列で x 以上の最初の位置。見つからなければ endIndex。
  ///
  ///     [1, 2, 2, 4].bisectLeft(2)  // 1
  @available(*, deprecated, renamed: "bisectLeft(_:)")
  func 下限境界(_ x: Element) -> Index {
    bisectLeft(x)
  }

  /// 昇順の列で x より大きい最初の位置。見つからなければ endIndex。
  ///
  ///     [1, 2, 2, 4].bisectRight(2)  // 3
  @available(*, deprecated, renamed: "bisectRight(_:)")
  func 上限境界(_ x: Element) -> Index {
    bisectRight(x)
  }
}

public extension Collection {
  /// 答えで二分探索。false から true に切り替わる最初の添字を返す。すべて false なら endIndex。
  ///
  ///     (0..<100).partitioningIndex { $0 * $0 >= 30 }  // 6
  @available(*, deprecated, renamed: "partitioningIndex(where:)")
  func 答えで二分探索(where ok: (Element) -> Bool) -> Index {
    partitioningIndex(where: ok)
  }
}
