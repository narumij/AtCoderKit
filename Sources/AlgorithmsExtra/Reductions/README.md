# Reductions と scanl

Swift Algorithms の初期値付き `reductions` は、Haskell の [`scanl`](https://hackage.haskell.org/package/base-4.21.0.0/docs/Data-List.html#v:scanl) に対応する。入力を左から順に畳み込み、初期値と各ステップの結果を順に返す。

```swift
import Algorithms

[1, 2].reduce(0, +)      // 3
[1, 2].reductions(0, +)  // [0, 1, 3]
[Int]().reductions(0, +) // [0]
```

入力が n 個なら履歴は n + 1 個。空の入力でも初期値があるので、履歴の末尾は常に `reduce` の結果と一致する。Haskell では `last (scanl f z xs) == foldl f z xs` と書ける。

## 失敗や分岐を伴う場合

[Reduce と foldM](../Reduce/README.md) と同じように、各ステップで失敗や分岐を扱える。ここでは入力と候補列が有限で、各ステップが純粋かつ Swift の `throw` を使わない場合の結果を比較する。

| 操作 | 履歴の型（状態を S とする） | 履歴の扱い |
|---|---|---|
| `reductions` | `[S]` | 初期値から最後までの履歴を一つ返す |
| [`maybeReductions`](MaybeReductions.swift) | `[S]?` | 途中で `nil` になれば全体が `nil` |
| [`resultReductions`](ResultReductions.swift) | `Result<[S], E>` | 最初の失敗で打ち切り、そのエラーを返す |
| [`flatReductions`](FlatReductions.swift) | `[[S]]` | 入力を最後まで消費した経路ごとに履歴を一つ返す |

たとえば、各数を足すかどうかで分岐すると、4 通りの履歴が得られる。

```swift
import AlgorithmsExtra

let paths = [1, 2].flatReductions(0) { sum, x in [sum, sum + x] }
// [[0, 0, 0], [0, 0, 2], [0, 1, 1], [0, 1, 3]]

paths.map { $0.last! }  // [0, 2, 1, 3]
[1, 2].flatReduce(0) { sum, x in [sum, sum + x] }  // [0, 2, 1, 3]
```

各履歴の末尾を取り出すと、順序も重複も含めて `flatReduce` と一致する。候補が尽きた枝の途中経過は残らない。`lazy.flatReductions` も、完成した履歴を一つずつ返す。[履歴と最終状態のテスト](../../../Tests/AlgorithmsExtraTests/Reductions/FlatReductionsTests.swift)

## 初期値なしの scanl1

Swift Algorithms の `reductions(_:)` は Haskell の [`scanl1`](https://hackage.haskell.org/package/base-4.21.0.0/docs/Data-List.html#v:scanl1) に対応する。先頭要素を初期値として残りの要素を処理するため、状態と入力要素の型は等しい。要素が一つならステップを呼ばず、その要素だけの履歴を返す。

```swift
[10, 3, 2].reductions(-)                // [10, 7, 5]
[10, 3, 2].maybeReductions(-)           // Optional([10, 7, 5])
[10, 3, 2].flatReductions { [$0 - $1] } // [[10, 7, 5]]
```

| 操作 | 初期値あり | 初期値なし | 初期値なしで入力が空のとき |
|---|---|---|---|
| 通常 | `reductions(z, step)` | `reductions(step)` | `[]` |
| Optional | `maybeReductions(z, step)` | `maybeReductions(step)` | `.some([])` |
| Result | `resultReductions(z, step)` | `resultReductions(step)` | `.success([])` |
| 分岐 | `flatReductions(z, step)` | `flatReductions(step)` | `[[]]` |

空入力では一度も失敗や枝刈りが起きない。`flatReductions` の `[[]]` は空の履歴が一つあることを表し、すべての枝が途中で途切れた場合の `[]` と区別する。遅延版も同じ規則に従う。

## Transduce からの導出

[`transduce`](../Transduce/README.md) は次の状態と今回の出力を別々に指定できる。両方に同じ値を渡し、出力列の先頭に初期値を加えると `scanl` の履歴になる。

```swift
let path = [1, 2].transduce(0) { sum, x in
  let next = sum + x
  return (next, next)
}
[0] + path.outputs  // [0, 1, 3]
```

初期値付きの 3 実装は、それぞれ `maybeTransduce`、`resultTransduce`、`flatTransduce` にこの変換を適用している。Haskell では `mapAccumM` のモナドをそれぞれ `Maybe`、`Either e`、リストに定め、同じ手順で導出できる。
