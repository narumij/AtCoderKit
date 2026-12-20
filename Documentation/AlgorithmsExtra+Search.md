# 全探索から DP へ。解を数える、探す、復元する

**判定のために書いた遷移を、そのまま使って解を復元できる。** たとえば、いくつかの品物を選んで合計を 10 にできると分かったあと、どの品物を選んだかも知りたい。同じ合計になる選び方が複数あれば、2 番目の選び方も取り出せる。

## 何を取り出したいか

| 欲しいもの | 使う操作 | 提供場所 |
|---|---|---|
| 各列から一つずつ選んだ組 | [product、cartesianProduct](AlgorithmsExtra.md) | 公開 |
| それまでの選択に応じて候補が変わる組 | [selections](../Sources/AlgorithmsExtra/Selections.swift) | 公開 |
| 各部分集合の合計など | [subsetReductions](../Sources/AlgorithmsExtra/SubsetReductions.swift) | 公開 |
| 入力を最後まで使った状態、または探索途中の全状態 | [flatReduce、flatReductions](AlgorithmsExtra+DFS.md) | 公開 |
| ある解の順位範囲、ある順位の解 | [RankedPaths](../Sources/AlgorithmsExtra/RankedPaths.swift) | 公開 |
| 条件を満たす第 K 解の選択経路 | [flatReduceChoices](../Tests/ExperimentalTests/FlatReduceBlocks.swift) | 試作 |
| 最大値・最小値と、それを達成する第 K 解の選択経路 | [optimalChoices](../Tests/ExperimentalTests/OptimalChoices.swift) | 試作 |
| 列挙順の区間集計と、集計値が条件を満たす境界 | [flatReduceBlocks](../Tests/ExperimentalTests/FlatReduceBlocks.swift) | 試作 |
| 最短経路の復元・最短経路間の得点比較 | [ShortestPaths](../Tests/ExperimentalTests/ShortestPaths.swift) | 試作 |

公開機能は `import AtCoderKit` で使える。試作は [ExperimentalTests](../Tests/ExperimentalTests/) 内にあり、パッケージをインポートしただけでは使えない。以下の順位と候補番号はすべて 0 始まり。例の `try` はエラーを送出できる場所で使う。

## 部分和で判定から復元までを追う

### 1. 合計を 10 にできるか（公開）

```swift
let weights = [3, 7, 2, 5]

func step(_ sum: Int, _ weight: Int) -> [Int] {
  [sum, sum + weight]
}

let exists = weights.flatReduce(0, step).contains(10)  // true
```

一つの品物に対して「選ばない」「選ぶ」の順に次の合計を返す。`flatReduce` は入力を最後まで使ったときの合計を一つずつ返す。`contains` は最初の 10 で止まる。

### 2. どれを選んだか（試作）

```swift
let first = try weights.flatReduceChoices(0, step, at: 0) { $0 == 10 }
let second = try weights.flatReduceChoices(0, step, at: 1) { $0 == 10 }
```

| 順位 | 各段の候補番号 | 選んだ品物 |
|---|---|---|
| 0 | `[1, 0, 1, 1]` | 3 + 2 + 5 |
| 1 | `[1, 1, 0, 0]` | 3 + 7 |
| 2 | `nil` | 3 通り目はない |

どちらも 3 を選ぶ。次の 7 を選ばない枝が先なので、3 + 2 + 5 が先に来る。問題文で「小さい順に K 番目」と指定されたら、候補をたどる順がその順序と一致するかを確かめる。

返る番号は **その段で `step` が実際に返した候補列の添字**。たとえば候補を絞って「選ぶ」だけを返せば、その番号は 0 になる。番号から操作を読み取るには、この対応を保つ必要がある。

### 3. 同じ状態に合流しても、なぜ復元できるのか

重さが `[0, 5]` なら、最初の 0 を選んでも選ばなくても、残りは「合計 0 から 5 を処理する」になる。

```text
                      ┌─ 0 を選ばない ─┐
合計 0 ───────────────┤                 ├─ 合計 0 ─┬─ 5 を選ばない → 0
                      └─ 0 を選ぶ ─────┘          └─ 5 を選ぶ     → 5
```

合流後に 5 を作る方法は 1 通り。それを使う枝が二つあるので、根からは 2 通りになる。**合流した先の計算を共有し、そこへ入る枝の順序と重複は残す。** これで `[0, 1]` と `[1, 1]` を区別できる。

復元時は先頭の枝から解の件数を見る。求める順位が枝の件数以上なら、その件数を引いて次の枝に進む。小さければその枝に入る。利用者が遷移元の表を用意し、終点から逆にたどって結果を反転する手順は要らない。

## 最適な選び方を復元する（試作）

容量 5 のナップサックに、重さと価値が順に (2, 3)、(3, 4)、(5, 7) の品物を入れる。ここでは各候補に **次の状態と得点の増分** を持たせる。

```swift
let items = [(2, 3), (3, 4), (5, 7)]

func pack(_ room: Int, _ item: (Int, Int)) -> [(Int, Int)] {
  let (weight, value) = item
  return weight <= room ? [(room, 0), (room - weight, value)] : [(room, 0)]
}

let best = try items.optimalChoices(5, pack, by: >)
let another = try items.optimalChoices(5, pack, at: 1, by: >)
```

| 順位 | `score` | `choices` | 選び方 |
|---|---:|---|---|
| 0 | 7 | `[0, 0, 1]` | 重さ 5 の品物だけ |
| 1 | 7 | `[1, 1, 0]` | 重さ 2 と 3 の品物 |
| 2 | — | — | 戻り値は `nil` |

**順位は同点の最適解の中で数える。** 価値が 7 に届かない選び方は候補に入らない。

残りの品物と空き容量が同じなら、これから追加できる最大価値も同じになる。そこで状態には空き容量だけを持たせる。各候補の増分にその先の最大価値を足し、最大値を達成する枝の件数だけを合計する。あとは部分和と同じ手順で復元できる。

最小化には `by: <` を使う。[終点を指定する最小コスト経路の例](../Tests/ExperimentalTests/OptimalChoicesTests.swift) では、各段で（移動先、コスト）を返し、`accepting: { $0 == 1 }` で終点を絞る。入力一つにつき一段進むので、段数が決まっている経路に使える。得点は加算で大小や同点の関係が保たれ、途中の和も型に収まる必要がある。

## 全探索の結果を、実体化しない整列済みコレクションとして扱う

一つの枝を最後までたどってから次の枝に進むと、各部分木の結果は列挙順で連続する。件数が分かれば、枝を丸ごと飛ばせる。集計値も分かれば、枝を丸ごと足し込める。

### 順位から解を探す

```swift
let pairs = rankedCombinations(of: 4, taking: 2)!
let pair = pairs.unrank(3)       // [1, 2]
let ranks = pairs.rank([1, 2])   // 3..<4
```

列挙順は `01, 02, 03, 12, 13, 23`。先頭が 0 の枝に 3 件あるので、順位 3 は次の枝の先頭になる。`rank` は同じ経路で終わる結果が複数ある場合も表せるよう、順位を半開区間で返す。

| 問い | 操作 | 前提 |
|---|---|---|
| 順列・組合せ・直積の順位を相互変換したい | [rankedPermutations、rankedCombinations、rankedProduct](../Sources/AlgorithmsExtra/RankedEnumeration.swift) | 総数が `Int` に収まる |
| 存在しないキーの挿入位置や接頭辞の範囲を知りたい | [bisectLeft、bisectRight、prefixRange](../Tests/ExperimentalTests/SortedRankedPaths.swift)（試作） | 兄弟のキーが昇順で、親で終わる解が子孫より先 |
| 総数が巨大でも第 K 解だけ欲しい | [CappedPaths](../Tests/ExperimentalTests/CappedPaths.swift)（試作） | 枝の件数を残り順位 + 1 まで求められる |
| 直積や順列で各段の枝が同じ件数を持つ | [unrankProduct、unrankPermutation](../Tests/ExperimentalTests/DirectUnrank.swift)（試作） | 末尾の軸から幅で割った余りが選択位置になる |

整列の基準は経路の順序。部分和の例では最初の 4 件が `0, 5, 2, 7` で、合計の昇順にはならない。ここでいうコレクションは使い方の対応を指し、Swift の `Collection` への適合や定数時間のアクセスを意味しない。

### 区間を集計する（試作）

冒頭の `weights` と `step` を再利用する。各選び方の合計を列挙順に並べ、その列に対して問い合わせる。

```swift
if let sums = try weights.flatReduceBlocks(
  0, step, evaluating: { $0 }, identity: 0, combine: +
) {
  let prefix = sums.prefixReduction(4)                    // 14
  let middle = sums.rangeReduction(1..<3)                  // 7
  let right = sums.maxRight(from: 0) { $0 <= 7 }          // 3
  let left = sums.minLeft(before: 4) { $0 <= 9 }          // 2
}
```

| 問い合わせ | この例で使う値 | 結果の読み方 |
|---|---|---|
| `prefixReduction(4)` | 0 + 5 + 2 + 7 | 先頭 4 件の総和 |
| `rangeReduction(1..<3)` | 5 + 2 | 順位 1 と 2 の総和 |
| `maxRight(from: 0)` | 0 + 5 + 2 | 総和が 7 以下となる最大の右端は 3 |
| `minLeft(before: 4)` | 2 + 7 | 総和が 9 以下となる最小の左端は 2 |

区間集計では部分木を元の順で結合する。結合則と単位元があれば、引き算ができない最小値や、順序が変わると答えが変わる文字列連結も扱える。

境界探索では空区間で条件が真になり、区間を広げて一度偽になったら真に戻らないことが必要になる。上の例はすべての重さが非負なので使える。負の値を含む総和ではこの条件が崩れうる。

## BFS で段数を決めてから、最短経路を復元する（試作）

盤面で最短の移動回数が分からなくても、BFS で距離が分かれば、その回数だけ進む探索に変えられる。[ShortestPaths](../Tests/ExperimentalTests/ShortestPaths.swift) は 1 回の移動で進める頂点を隣接列として受け取る。

```swift
let graph = [[1, 2], [3], [3], [4, 5], [6], [6], []]
if let paths = ShortestPaths(from: 0, to: 6, neighbors: { graph[$0] }) {
  let distance = paths.distance             // 4
  let count = paths.count                   // 4
  let route = paths.path(at: 1)             // [0, 1, 3, 5, 6]
  let required = paths.mandatoryVertices    // [0, 3, 6]
}
```

0 から 1 と 2 に分かれ、3 で合流し、4 と 5 に分かれて 6 に着く。初めて 6 を見つけた時点で止めると、もう一方から 6 に届く辺を取りこぼす。そこで同じ段の頂点を最後まで調べる。

始点からの距離が 1 増える辺のうち、最短の歩数で終点に届くものだけを残す。どの最短経路も各段から必ず一つの頂点を通る。残った頂点がその段に一つしかなければ、全経路がそこを通る。

| 欲しいもの | 操作 | 順序や条件 |
|---|---|---|
| 第 K 経路 | `path(at:)` | 各頂点の隣接列の順に選ぶ |
| たどった辺の番号 | `choices(at:)` | 元の隣接列の添字。同じ行き先の平行辺も区別する |
| 最短経路のうち、得点が最も高いもの | [optimalPath](../Tests/ExperimentalTests/ShortestPaths+Queries.swift) | 最短の歩数を先に固定し、その中で得点を比べる |
| 順位の区間に含まれる経路の得点合計 | [scoreSums](../Tests/ExperimentalTests/ShortestPaths+Scores.swift) | 経路の順序は得点で並べ替えない |

たとえば [5×5 の盤面](../Tests/ExperimentalTests/ShortestPathGridTests.swift) で、最短経路のうち指定の 2 マスをなるべく多く通るものを探す。最短 8 歩の 36 経路中、両方を通る 16 経路を `optimalPath` で一つずつ復元できる。遠回りして得点を稼ぐ経路は対象に含まれない。

到達不能なら初期化が失敗する。始点と終点が同じなら 0 歩の経路が 1 本ある。経路数が `Int` を超えたときは `count`、`ranking`、`scoreSums` が `nil` になるが、`path(at:)` と `choices(at:)` は使える。

### 合流前の得点が違っても、合流後の計算を共有できる

上の例で、頂点 3 に着くまでの得点を p とする。そこから 4 を通ると 2 点、5 を通ると 3 点を得るなら、2 経路の合計は (p + 2) + (p + 3) = 2p + 5 になる。どちらから 3 に着いても、残りの経路数 2 と得点の総和 5 は変わらない。

**枝全体の得点合計 = 合流までの得点 × 残りの経路数 + 合流後の得点の総和**

この式を使うと、合流までの得点は問い合わせの際に持ち回ればよい。[60 段の二択の例](../Tests/ExperimentalTests/ShortestPathScoreTests.swift) では、各段の 2 本の辺が同じ次の頂点に届き、片方だけがその桁のビットに相当する点数を持つ。全経路の得点は 0 から 2⁶⁰ − 1 まで互いに異なる。辺の採点は 120 回で済む。

ただし、そこまでの得点によって次に進める辺が変わる場合には、頂点だけでは以後の計算を決められない。

## どこまで計算を省けるか

| 手元にある情報 | 選べる方法 | 先に必要な計算 |
|---|---|---|
| 次の候補を作れる | `flatReduce` | 要求されたところまで探索する |
| 同じ位置と状態なら続きが同じ | `flatReduceBlocks`、`flatReduceChoices`、`optimalChoices` | 到達する位置と状態の組ごとに候補を調べる |
| 部分木の件数と集計値を直接計算できる | [RankedPathReductions](../Tests/ExperimentalTests/RankedPathReductions.swift) | 問い合わせ時に必要な枝の情報を求める |
| 既に作った部分列を繰り返し連結する | [ReductionBlocks](../Tests/ExperimentalTests/ReductionBlocks.swift) | 連結ごとに長さと集計値を保存する |

たとえば 60 個の要素から選んだ**個数**だけを考える。先頭から i 個を処理した段階で、選択済み個数は 0 から i まで。同じ段の同じ個数から先は、どの要素を選んできたかによらず同じ列になる。

[この例のテスト](../Tests/ExperimentalTests/FlatReduceBlocksTests.swift) では、解は 2⁶⁰ 通りあるが、遷移の呼び出しは 1 + 2 + … + 60 = 1,830 回で済む。終状態の 61 通りを含めると 1,891 状態になる。件数は `Int` に収まるが、選択済み個数の総和は 60 × 2⁵⁹ なので `Int128` を使っている。

一方、重さが 1, 2, 4, 8, … の部分和は、同じ段で合計がすべて異なる。合計を状態にすると同じ状態に合流しない。得点の総和だけを求めるなら、前節のように合計を状態から外せる。先頭の数件だけでよければ、全状態を調べる前に止められる `flatReduce` が向いている。

試作の集計は結果件数が `Int` に収まる場合に使える。空入力には初期状態が 1 件あり、途中ですべての枝が途切れた場合は `flatReduceBlocks` が `nil` を返す。復元の二つの試作は件数に上限を設けるので、総数が `Int` を超えても使える。ただし、状態数や枝数まで減るわけではない。

探索途中の状態や深さが決まっていない経路については [DFS](AlgorithmsExtra+DFS.md)、接頭辞を共有する木については [Trie](AlgorithmsExtra+Trie.md) を参照。
