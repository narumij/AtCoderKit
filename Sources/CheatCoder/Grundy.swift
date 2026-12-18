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

/// Returns the Grundy numbers for states `0...n` in increasing order.
///
/// - Parameters:
///   - n: The largest state index. Must be nonnegative.
///   - next: For state `i`, returns the indices reachable in one move, all in `0..<i`.
///
/// The value at each index is the smallest nonnegative integer missing from
/// the values of its successors. Terminal states have value zero.
///
///     let g = grundy(upTo: 5) { i in
///       [i - 2, i - 3].filter { $0 >= 0 }
///     }
///     // [0, 0, 1, 1, 2, 0]
///
/// - Complexity: Expected O(n + 1 + m) time for m moves in total, assuming
///   constant time per call to `next` plus constant time per move generated.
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

/// 石取りゲームで、山の石の数ごとにグランディ数を求める（鉄則本 A34）。
///
/// `upTo` には最大の石の数を渡す。状態 i から 1 手で移れる状態を 0..<i の範囲で返す。
/// 手がない状態の値は 0。独立した山から毎回 1 つを選んで操作し、手がない側が負ける場合、
/// 各山の値の XOR が 0 なら後手が勝つ。
///
///     let g = グランディ数(upTo: 5) { i in
///       [i - 2, i - 3].filter { $0 >= 0 }  // 2 個か 3 個取る
///     }
///     // g は [0, 0, 1, 1, 2, 0]
///     [2, 3].map { g[$0] }.xor()  // 1 ^ 1 = 0 なので後手勝ち
@available(*, deprecated, renamed: "grundy(upTo:_:)")
func グランディ数<Moves: Sequence<Int>>(upTo n: Int, _ next: (Int) -> Moves) -> [Int] {
  grundy(upTo: n, next)
}
