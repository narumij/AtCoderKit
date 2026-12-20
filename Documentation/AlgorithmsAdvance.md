# AlgorithmsAdvance — 探索の途中結果を使う

[AlgorithmsExtra](AlgorithmsExtra.md) は列の選び方と集計を扱う。AlgorithmsAdvance は探索中にどの情報を残すかを扱う。たとえば、同じ合計になる選び方を数えるときと、そのうち一つを復元するときでは、必要な情報が違う。

このパッケージ内で使うには、利用側のターゲットの依存に `AlgorithmsExtra` と `AlgorithmsAdvance` を追加する。`import AtCoderKit` で使えるのはこのうち `AlgorithmsExtra` のみ。

順列・組合せ・直積を列挙せずに順位から取り出すには、`AlgorithmsAdvance` の [rankedPermutations、rankedCombinations、rankedProduct](AlgorithmsExtra+Search.md) を使う。これらが返す `RankedPaths` も同じモジュールにある。

## 同じ状態に合流するとき

```swift
import AlgorithmsExtra
import AlgorithmsAdvance

let weights = [3, 7, 2, 5]
func step(_ sum: Int, _ weight: Int) -> [Int] { [sum, sum + weight] }

let sums = weights.flatReduce(0, step)
let count = Array(weights.frontierReductions(0, unit: 1, step)).last?[10]
let second = try weights.flatReduceChoices(0, step, at: 1) { $0 == 10 }
```

`step` は「選ばない」「選ぶ」の順に次の合計を返す。`sums` には 10 が 2 回現れる。`count` は 2、`second` は [1, 1, 0, 0] で、3 と 7 を選んだことが分かる。

| 欲しいもの | 操作 | 何を保存するか |
|---|---|---|
| 各段で合計が 10 になる件数 | `frontierReductions` | その段の各合計に至るまでの件数 |
| 合計が 10 になる第 K 解 | `flatReduceChoices` | 今の合計から条件を満たすまでの残りの選び方の件数 |
| 列挙順の区間の集計 | `flatReduceBlocks` | 今の合計から始まる結果の件数と集計値 |

前から件数を足すと選択の順序は失われる。第 K 解を求めるときは、各候補の先に何件の解があるかを調べる。順位 K は 0 始まりとする。先頭の候補の先に K 件より多くの解があればその候補を選び、それ以外はその件数を K から引いて次へ進む。

復元と区間集計は、同じ入力位置・同じ状態から先の結果を一度だけ計算する。この部分を内部の [foldSuffixes](../Sources/AlgorithmsAdvance/FoldSuffixes.swift) で共有する。同じ状態へ進む候補が二つあれば、結果は二度使う。過去の選択によって次の候補が変わるなら、その違いを状態に含める必要がある。

## 操作を選ぶ

| 問い | 使うもの |
|---|---|
| 最適値を達成する選び方や、列挙結果の区間を求めたい | [全探索から DP へ](AlgorithmsExtra+Search.md) |
| 最短距離や経路を求めたい | [幅優先探索](AlgorithmsExtra+BFS.md) |
| 共通の先頭部分を持つ列をまとめたい | [Trie](AlgorithmsExtra+Trie.md) |
