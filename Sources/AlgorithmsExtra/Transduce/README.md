# Transduce と mapAccumL・mapAccumM

Transduce は、左から順に入力を読み、各ステップで「次に渡す状態」と「今回の出力」を一つずつ返す。即時版は最後の状態を `accumulator`、出力を入力順に並べた配列を `outputs` として返す。

たとえば 998 + 9 の筆算では、一の位から順に足すと、繰り上がりを含める前の各桁の和は 17、9、9 になる。次の桁に渡す状態は繰り上がり、出力はその桁に書く数字である。

```swift
let (carry, digits) = [17, 9, 9].transduce(0) { carry, sum in
  let total = sum + carry
  return (total / 10, total % 10)
}
// carry == 1
// digits == [7, 0, 0]  （一の位から順に格納）
```

## Haskell との対応

即時版の `transduce` は Haskell の [`mapAccumL`](https://hackage.haskell.org/package/base-4.21.0.0/docs/Data-Traversable.html#v:mapAccumL) に対応する。失敗や分岐を扱う3種類は、[`mapAccumM`](https://hackage.haskell.org/package/base-4.21.0.0/docs/Data-Traversable.html#v:mapAccumM) をそれぞれのモナドに特殊化したものである。

| Swift | Haskell | 状態と出力の組の扱い |
|---|---|---|
| [`transduce`](Transduce.swift) | `mapAccumL` | 各入力から一組を得る |
| [`maybeTransduce`](MaybeTransduce.swift) | `mapAccumM` / `Maybe` | 最初の `nil` で打ち切り、全体を `nil` とする |
| [`resultTransduce`](ResultTransduce.swift) | `mapAccumM` / `Either e` | 最初の失敗で打ち切り、そのエラーを返す |
| [`flatTransduce`](FlatTransduce.swift) | `mapAccumM` / リスト | 候補ごとに分岐し、最後まで進んだ経路ごとに結果を返す |

[`traverse`](../Collect/README.md) に状態の受け渡しを加えると、各入力の変換に直前の状態を使える。Haskell では、これを `StateT` 上の `traverse` として表せる。Swift の見本では、状態と出力列の組を [Reduce](../Reduce/README.md) の累積値にしている。

## 遅延版で一つずつ受け取るもの

- `lazy.transduce` は各ステップの出力を一つずつ返す。筆算の例では 7、0、0 を順に受け取る。最後の繰り上がりも必要なら即時版を使う。
- `lazy.flatTransduce` は深さ優先で探索し、経路が完成するたびに最後の状態と出力列の組を返す。
