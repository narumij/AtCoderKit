import AtCoderKit

// 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

extension Sequence where Element == Int {
  /// 列に含まれない最小の非負整数。重複や負数は結果に影響しない。
  ///
  ///     [0, 1, 3, 1].mex()  // 2
  func mex() -> Int {
    let seen = Set(self)
    var x = 0
    while seen.contains(x) { x += 1 }
    return x
  }

  /// 最小除外数。使い方は `mex()` を参照。
  @available(*, deprecated, renamed: "mex()")
  func 最小除外数() -> Int {
    mex()
  }
}

/// 0...n の各状態の Grundy 数を順に求める。状態 i からの遷移先は 0..<i に限る。
/// 遷移先がなければ 0。独立した山を組み合わせるときは各山の値の XOR を取る。
///
///     let g = grundy(upTo: 5) { i in
///       [i - 2, i - 3].filter { $0 >= 0 }
///     }
///     // [0, 0, 1, 1, 2, 0]
///     let win = [2, 3].map { g[$0] }.xor() != 0  // false
func grundy<Moves: Sequence<Int>>(upTo n: Int, _ next: (Int) -> Moves) -> [Int] {
  precondition(n >= 0)
  var g: [Int] = []
  g.reserveCapacity(n + 1)
  for i in 0...n {
    let value = next(i).map { g[$0] }.mex()
    g.append(value)
  }
  return g
}

/// Grundy 数の表。使い方は `grundy(upTo:_:)` を参照。
@available(*, deprecated, renamed: "grundy(upTo:_:)")
func グランディ数<Moves: Sequence<Int>>(upTo n: Int, _ next: (Int) -> Moves) -> [Int] {
  grundy(upTo: n, next)
}
