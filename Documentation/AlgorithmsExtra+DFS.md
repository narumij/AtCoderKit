# 固定深さの探索

`import AlgorithmsExtra` で、入力の各要素を探索の一段として扱える。次の候補がそれまでの選択に依存する場合は、現在の状態と入力から候補列を作る。空の候補列を返すと、その枝の探索が終わる。

## 部分和が 10 になる選び方はあるか

```swift
let weights = [3, 7, 2, 5]

func step(_ sum: Int, _ weight: Int) -> [Int] {
  [sum, sum + weight]
}

let exists = weights.lazy.flatReduce(0, step).contains(10)  // true
```

一つの品物に対して「選ばない」「選ぶ」の順に次の合計を返す。`flatReduce` は入力を最後まで使ったときの合計を一つずつ返す。`contains` は最初の 10 で止まる。

全ての部分和を添字から引きたい場合は [reduceSubsets](../Sources/AlgorithmsExtra/EnumerationReduce/ReduceSubsets.swift) を使う。先頭の要素が最下位ビットに対応する。

```swift
let sums = weights.reduceSubsets(0, +)
print(sums[0b0011])  // 10（3 + 7）
print(sums[0b1101])  // 10（3 + 2 + 5）
```

列挙順は異なる。`step` の順に深さ優先でたどると、先に 7 を選ばない枝で 10 に達する。`reduceSubsets` はビットマスクの昇順に結果を格納する。

## ちょうど 2 歩進んだ先を求める

1 から始めて、3 未満の数 n からは 2n と 2n + 1 に進めるとする。

```text
       1          0 歩
      / \
     2   3        1 歩
    / \
   4   5          2 歩
```

```swift
func children(_ n: Int, _ depth: Int) -> [Int] {
  n < 3 ? [2 * n, 2 * n + 1] : []
}

let steps = 0..<2
print(Array(steps.lazy.flatReduce(1, children)))      // [4, 5]
```

## 経路ごとに履歴を残す

[flatReductions](../Sources/AlgorithmsExtra/Reductions/FlatReductions.swift) は初期状態から最後まで進めた経路を一つずつ返す。同じ木で、出発点 1 から 2 歩進めた経路を列挙する。

```swift
let paths = steps.lazy.flatReductions(1, children)
print(Array(paths))  // [[1, 2, 4], [1, 2, 5]]
```

頂点 3 では 2 歩目に進めないため、経路 `[1, 3]` は結果に含まれない。

各経路の末尾を取ると、`flatReduce` と同じ順で 4 と 5 が得られる。

**訪問順と終点を両方記録しても、経路を復元できない場合がある。** 例えば、根 0 の子は順に 1 と 2 で、片方だけがさらに 2 へ進めるとする。

| さらに進める子 | 訪問順 | 2 歩後の状態 | 2 歩進んだ経路 |
|---|---|---|---|
| 1 | 0, 1, 2, 2 | 2 | 0 → 1 → 2 |
| 2 | 0, 1, 2, 2 | 2 | 0 → 2 → 2 |

### 平行辺を区別する

次の例では、頂点 0 から 1 へ向かう辺が 2 本ある。どちらを通っても頂点列は同じだが、選んだ辺の番号は異なる。

```swift
let graph = [[0, 1, 1, 2], [1, 3], [3], []]
let steps = 0..<2
let vertices = steps.flatReductions(0) { v, _ in graph[v] }
print(vertices.filter { $0.last == 3 })  // [[0, 1, 3], [0, 1, 3], [0, 2, 3]]

let routes = steps.flatTransduce(0) { v, _ in
  graph[v].enumerated().map { ($0.element, $0.offset) }
}
print(routes.filter { $0.accumulator == 3 }.map { $0.outputs })  // [[1, 1], [2, 1], [3, 0]]
```

`flatReductions` は同じ頂点列を 2 件とも残す。辺番号を復元したいときは、`flatTransduce` で次の頂点を状態に、隣接リスト内の添字を出力にする。

## 集合分割では最後の状態を受け取る

[ABC310 D](https://atcoder.jp/contests/abc310/tasks/abc310_d) と [ABC390 D](https://atcoder.jp/contests/abc390/tasks/abc390_d) では、次の要素を既存の組に加えるか、新しい組を一つ作る。今の組数が m なら、選べる番号は `0...m`。新しい組には必ず m を割り当てると、組の名前だけが違う分け方を重複して数えずに済む。

全要素の所属が決まってから採点するので、ここでは `flatReduce` を使える。

| 問題 | 各組に持つ値 | 要素を追加するときの処理 |
|---|---|---|
| ABC310 D | 所属する人のビット集合 | 相性の悪い人がいる組を除き、残り人数で指定の組数に届くか調べる |
| ABC390 D | 石の個数の和 | 全組の XOR から変更前の和を XOR で消し、変更後の和を XOR で加える |
