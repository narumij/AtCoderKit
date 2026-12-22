# Reduce と foldM

下表の各操作は、Haskell の [`foldM`](https://hackage.haskell.org/package/base-4.21.0.0/docs/Control-Monad.html#v:foldM) をそれぞれのモナドに特殊化したものに対応する。たとえば、`flatReduce` はリストモナドに特殊化した `foldM` である。

ここでは入力と候補列が有限で、各ステップが純粋かつ Swift の `throw` を使わない場合の結果を比較する。

| Haskell の `m` | Swift | 1 ステップの結果 |
|---|---|---|
| `Identity` | 標準の `reduce` | 次の状態を一つ返す |
| `Maybe` | [`maybeReduce`](MaybeReduce.swift) | `nil` なら計算全体を打ち切る |
| `Either e` | [`resultReduce`](ResultReduce.swift) | `.failure` なら最初のエラーを返す |
| リスト `[]` | [`flatReduce`](FlatReduce.swift) | 次の状態を 0 個以上返す。候補がなければその枝だけが終わる |

リストに特殊化した `foldM` では、初期状態を一つだけ持つ列から始め、各入力で候補を `flatMap` でつなぐ。

```swift
let sums = [1, 2].flatReduce(0) { sum, x in [sum, sum + x] }
// [0] → [0, 1] → [0, 2, 1, 3]
```

## 分割則

入力をどこで分けても、前半の各結果を初期状態として後半をたどれば、全体を一度に畳み込んだ結果と順序・重複まで一致する。

```swift
(xs + ys).flatReduce(initial, step)
xs.flatReduce(initial, step).flatMap { ys.flatReduce($0, step) }
```

入力と候補列が有限で、`step` が純粋な場合に成り立つ。即時版は同じ深さの枝をまとめて進め、遅延版は一枝ずつ深くたどるため、`step` の呼び出し順は異なる。

[分割則のテスト](../../../Tests/AlgorithmsExtraTests/Reduce/FlatReduceTests.swift) では、空の入力を含め、両端と途中のすべての位置で分割して即時版と遅延版を照合している。
