# 全探索から DP へ。解を数える、探す、復元する

**判定のために書いた遷移を、そのまま使って解を復元できる。** たとえば、いくつかの品物を選んで合計を 10 にできると分かったあと、どの品物を選んだかも知りたい。同じ合計になる選び方が複数あれば、2 番目の選び方も取り出せる。

## 何を取り出したいか

| 欲しいもの | 使う操作 | 提供場所 |
|---|---|---|
| 各列から一つずつ選んだ組 | [product、cartesianProduct](AlgorithmsExtra.md) | AlgorithmsExtra |
| 初期値から完走までの状態の列 | [flatReductions](../Sources/AlgorithmsExtra/Reductions/FlatReductions.swift) | AlgorithmsExtra |
| 状態と別に残す出力列（平行辺の番号など） | [flatTransduce](../Sources/AlgorithmsExtra/Transduce/FlatTransduce.swift) | AlgorithmsExtra |
| それまでの選択に応じて候補が変わる組 | [flatSelections](../Sources/AlgorithmsExtra/Selections/FlatSelections.swift) | AlgorithmsExtra |
| 組の名前を区別しない集合分割 | [partitionLabels](../Sources/AlgorithmsAdvance/Enumeration/PartitionLabels.swift) | AlgorithmsAdvance |
| 各部分集合の合計など | [subsetReduce](../Sources/AlgorithmsExtra/EnumerationReduce/SubsetReduce.swift) | AlgorithmsExtra |
| 入力を最後まで使った状態 | [flatReduce](AlgorithmsExtra+DFS.md) | AlgorithmsExtra |
| 途中で途切れた枝を含む全状態の訪問順 | [flatExpand(preorder:_:)](AlgorithmsExtra+DFS.md) | AlgorithmsExtra |
| ある解の順位範囲、ある順位の解 | [RankedPaths](../Sources/AlgorithmsAdvance/RankedPaths/RankedPaths.swift) | AlgorithmsAdvance |
| 条件を満たす第 K 解の選択経路 | [flatReduceChoices](../Sources/AlgorithmsAdvance/Choices/FlatReduceChoices.swift) | AlgorithmsAdvance |
| 最大値・最小値と、それを達成する第 K 解の選択経路 | [optimalChoices](../Sources/AlgorithmsAdvance/Choices/OptimalChoices.swift) | AlgorithmsAdvance |
| 列挙順の区間集計と、集計値が条件を満たす境界 | [flatReduceBlocks](../Sources/AlgorithmsAdvance/ReductionBlocks/FlatReduceBlocks.swift) | AlgorithmsAdvance |
| 最短経路の復元・最短経路間の得点比較 | [ShortestPaths](../Sources/AlgorithmsAdvance/ShortestPaths/ShortestPaths.swift) | AlgorithmsAdvance |

例では `AlgorithmsExtra` と [AlgorithmsAdvance](AlgorithmsAdvance.md) をインポートする。以下の順位と候補番号はすべて 0 始まり。例の `try` はエラーを送出できる場所で使う。

## 部分和で判定から復元までを追う

### 1. 合計を 10 にできるか（AlgorithmsExtra）

```swift
let weights = [3, 7, 2, 5]

func step(_ sum: Int, _ weight: Int) -> [Int] {
  [sum, sum + weight]
}

let exists = weights.lazy.flatReduce(0, step).contains(10)  // true
```

一つの品物に対して「選ばない」「選ぶ」の順に次の合計を返す。`flatReduce` は入力を最後まで使ったときの合計を一つずつ返す。`contains` は最初の 10 で止まる。

### 2. どれを選んだか（AlgorithmsAdvance）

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

## 最適な選び方を復元する（AlgorithmsAdvance）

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

最小化には `by: <` を使う。[終点を指定する最小コスト経路の例](../Tests/AlgorithmsAdvanceTests/Choices/OptimalChoicesTests.swift) では、各段で（移動先、コスト）を返し、`accepting: { $0 == 1 }` で終点を絞る。入力一つにつき一段進むので、段数が決まっている経路に使える。得点は加算で大小や同点の関係が保たれ、途中の和も型に収まる必要がある。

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
| 順列・組合せ・直積の順位を相互変換したい | [rankedPermutations、rankedCombinations、rankedProduct](../Sources/AlgorithmsAdvance/Ranking/RankedEnumeration.swift)（AlgorithmsAdvance） | 総数が `Int` に収まる |
| 存在しないキーの挿入位置や接頭辞の範囲を知りたい | [bisectLeft、bisectRight、prefixRange](../Sources/AlgorithmsAdvance/RankedPaths/SortedRankedPaths.swift)（AlgorithmsAdvance） | 兄弟のキーが昇順で、親で終わる解が子孫より先 |
| 総数が巨大でも第 K 解だけ欲しい | [CappedPaths](../Sources/AlgorithmsAdvance/RankedPaths/CappedPaths.swift)（AlgorithmsAdvance） | 枝の件数を残り順位 + 1 まで求められる |
| 直積や順列で各段の枝が同じ件数を持つ | [unrankProduct、unrankPermutation](../Sources/AlgorithmsAdvance/Ranking/DirectUnrank.swift)（AlgorithmsAdvance） | 末尾の軸から幅で割った余りが選択位置になる |
| 組合せの総数が巨大でも第 K 解だけ欲しい | [unrankCombination](../Sources/AlgorithmsAdvance/Ranking/DirectUnrank.swift)（AlgorithmsAdvance） | 飛ばす枝の件数だけ正確に求める |

順位を求めるときは、選んだ枝より前の件数を足す。順位から復元するときは、同じ順に件数を引く。どちらも、その頂点で終わる解を子の枝より先に数える。重複する解があれば、一つの経路に複数の順位が対応する。

例えば 0〜4 から 3 個を選ぶと、先頭が 0 の組は 6 通りある。0 始まりの順位 5 はこの枝の最後の組 [0, 3, 4]、順位 6 は次の枝の最初の組 [1, 2, 3] になる。`unrankCombination` は件数が残り順位を超えた時点でその枝に入れる。件数と残り順位が等しい場合は枝を飛ばし、次の枝を順位 0 から調べる。


整列の基準は経路の順序。部分和の例では最初の 4 件が `0, 5, 2, 7` で、合計の昇順にはならない。ここでいうコレクションは使い方の対応を指し、Swift の `Collection` への適合や定数時間のアクセスを意味しない。

### 順位から復元するとき、途中で何を覚えておくか

[直積・順列・組合せの復元](../Sources/AlgorithmsAdvance/Ranking/DirectUnrank.swift)では、どれも選んだ位置の配列を返す。次の位置を決めるために使う情報はそれぞれ違う。

| 列挙 | 次の選択に必要な情報 | 出力の作り方 |
| --- | --- | --- |
| 直積 | 残りの商 | 末尾から割り、余りを対応する位置に書く |
| 順列 | 使用済みの位置を昇順に並べた配列 | `map` の外に置いた使用済みの位置を更新し、選んだ順に出力する |
| 組合せ | 直前に選んだ位置と残りの順位 | `maybeSelections` で出力の末尾を参照し、候補が尽きたら nil を返す |

順列で 3、1 の順に選ぶと、出力は `[3, 1]`、使用済みの位置は `[1, 3]` になる。未使用の位置を小さい順に数えるときに後者を使う。組合せで `[1, 3]` まで選んだら、次は 4 から探せばよい。どちらも 0 から n 未満の全候補を配列にする必要はない。

直積も商を状態、余りを出力とする [transduce の例](../Tests/AlgorithmsAdvanceTests/Integration/TransduceIntegrationTests.swift)で表せる。余りは末尾の桁から得られるため、実装では出力配列の後ろから書き込み、最後に反転する手間を省いている。

### 総数が Int に収まらないときの順位

[順位の計算](../Sources/AlgorithmsAdvance/Ranking/DirectRank.swift)も[復元](../Sources/AlgorithmsAdvance/Ranking/DirectUnrank.swift)も、位置と順位は 0 始まり。総数を求める必要はない。入力が不正な場合や、求める順位が Int に収まらない場合は nil を返す。

| 対象 | 位置から順位へ | 順位から位置へ |
| --- | --- | --- |
| 直積 | `rankProduct` で左から「順位 × 幅 ＋ 位置」を繰り返す | `unrankProduct` で右から商と余りに分ける |
| 順列 | `rankPermutation` で各位置から使用済みの小さい位置の数を引き、直積に戻す | `unrankPermutation` で使用済みの位置を飛ばす |
| 組合せ | `rankCombination` で飛ばした枝の件数をまとめて足す | `unrankCombination` で該当する枝を二分探索する |

たとえば `0..<4` から重複なく 3 個選ぶとき、`[2, 0, 3]` は残りの候補の中で順に
`[2, 0, 1]` 番目を選ぶ。最後の候補は `[1, 3]` なので、3 は 0 始まりで 1 番目になる。
各段の候補数は `[4, 3, 2]`。直積と同じ式で、順位は `((0 * 4 + 2) * 3 + 0) * 2 + 1 = 13` となる。

`rankPermutation` は各段で候補数と選択位置を求め、`maybeReduce` で順位を更新する。
逆に 13 を 2、3、4 の順に割り、商を次に渡すと余りは `[1, 0, 2]` になる。
`unrankPermutation` はこの商と余りを `maybeTransduce` で求め、余りを逆順に読んで元の順列を復元する。

[ABC150 C](https://atcoder.jp/contests/abc150/tasks/abc150_c) では二つの順列を 0 始まりに直して順位の差を取る。順列をすべて並べる手間はかからない。

```swift
let p = [1, 3, 2], q = [3, 1, 2]
func rank(_ a: [Int]) -> Int {
  rankPermutation(of: a.count, positions: a.map { $0 - 1 })!
}
print(abs(rank(p) - rank(q)))  // 3
```

組合せで、残り n 個から k 個選ぶとき、先頭の候補を d 個飛ばすと何通りを飛ばしたことになるか。全体から残りの候補だけで作れる組を引けばよい。

$$
\binom{n}{k}-\binom{n-d}{k}
$$

たとえば 5 個から 3 個選び、先頭の候補 0 と 1 を飛ばすと 10 − 1 = 9 通り。飛ばす件数は d に対して単調に増えるので、逆に順位から d を探せる。

最初の枝の件数が残り順位を超えたら、その枝に入る。このとき総数は計算しない。最初の枝を飛ばせる場合だけ、その件数に n を掛けて k で割ると総数が求まる。掛ける二つの数がともに Int に収まるため、64 ビット環境で途中の積は UInt128 に収まる。以降の枝の件数は最初の枝以下なので、引く側にも同じ計算を使える。

順列では、先頭の選択位置が 0 である間、選ぶ値は順に 0, 1, 2, … と決まる。最初に 0 以外を選んだ段を含めて残りが m 段なら、先頭の枝を一つ飛ばすだけで順位は少なくとも (m − 1)! になる。21! は 64 ビットの `Int.max` を超える。したがって表現できる順位なら、使用済みの値を個別に記録するのは末尾の最大 21 段で済む。順位を求めるときも、桁あふれが分かった段で打ち切る。

組合せの復元では、先頭の候補ほど続きの件数が多い。この性質から、二分探索の範囲を絞れる。

たとえば 0 から 5 までの整数から 2 個選ぶと、先頭の値が 0, 1, 2, 3, 4 の枝には順に 5, 4, 3, 2, 1 件ある。全体の平均は 3 件なので、順位 9 で飛ばせる枝は多くても 3 本。実際には最初の 2 本で 9 件になり、答えは `[2, 3]` になる。

一般に、枝が w 本、全体が T 件なら、先頭 d 本の件数は合計で少なくとも dT/w になる。順位 r で d 本を飛ばせるなら dT/w ≤ r なので、探索する枝番号の上限は ⌊rw/T⌋ になる。上限自身も答えになり得る。

さらに、先頭の枝の件数を F とすると、どの枝も F 件以下なので、少なくとも ⌊r/F⌋ 本は飛ばせる。r < F なら先頭の枝に決まる。r ≥ F なら先頭の枝を除き、残りの w − 1 本に同じ平均の議論を使える。実装では次の範囲だけを二分探索する。

$$
\left\lfloor\frac{r}{F}\right\rfloor
\le d \le
1 + \left\lfloor\frac{(r-F)(w-1)}{T-F}\right\rfloor
$$

先ほどの例で順位 9 なら、先頭の 5 件を除いた残りは 4 本で 10 件。上限は 1 + ⌊4 × 4 / 10⌋ = 2 に下がる。順位 5 なら上下限がともに 1 になり、二分探索も残り順位の計算に使う二項係数の再計算も不要になる。

固定幅の Int では k 段の直積と順列の順位計算・復元は O(k) 時間。組合せの順位計算は O(k²) 時間。組合せの復元は O(k² log(n + 2)) 時間で済む。[小さい列挙と巨大な順位の検算](../Tests/AlgorithmsAdvanceTests/Ranking/DirectRankTests.swift)

### 同じ文字を区別するかどうかで、順位が変わる

`aab` の 2 個の a に別の番号を付けると位置の順列は 6 通りになる。文字列として並べると `aab`、`aba`、`baa` の 3 通りで、`aba` の順位は 0 始まりで 1 になる。何を一つの枝と数えるかを先に決める。

| 問題 | 一つの枝 | 順位を求める方法 |
| --- | --- | --- |
| [ABC150 C](https://atcoder.jp/contests/abc150/tasks/abc150_c) | まだ使っていない値 | 全て異なるので `rankPermutation` が使える |
| [ABC202 D](https://atcoder.jp/contests/abc202/tasks/abc202_d) | a または b | a を置く位置の組合せと同じ辞書順になる |
| [ABC215 C](https://atcoder.jp/contests/abc215/tasks/abc215_c) | 残りが 1 個以上ある文字を 1 種類ずつ | 文字を一つ減らしてから、残りの異なる並べ方を数える |

2 種類で a の位置だけを見ればよい理由は、最初に文字が違う箇所で a が現れた側のほうが、次の a の位置も小さいからだ。

[重複を含む順列の実験](../Tests/AlgorithmsAdvanceTests/Candidates/UniquePermutationRankTests.swift)では、各文字の残り個数を状態にして `CappedPaths` に渡した。長さ L − 1 の列に同じ文字の j 個目を挿入する位置は L 通り。挿入後のどの列も、その文字を 1 個取り除く方法が j 通りある。したがって件数は「直前の件数 × L ÷ j」で更新できる。L は j 以上なので、順位を調べるのに十分な件数に達したら打ち切れる。

この実験では枝ごとに個数の配列をコピーしている。この数え方は全要素を使い切るときに限る。

### 途中の長さで止める順列と、変わらない候補番号

`baa` から 2 文字だけ選ぶとき、初出順を使う `uniquePermutationReduce` の列挙順は `ba, ab, aa`。値の辞書順にしたい場合は、最初に入力を整列する。

[部分順列の実験](../Tests/AlgorithmsAdvanceTests/Candidates/UniquePermutationRankTests.swift)では b を 0、a を 1 に固定する。最初に b を選ぶと次は a しか使えない。そこで b の枝を消して候補を詰めると、a の番号が 1 から 0 に変わる。b の枝を行き止まりとして残せば、a は何段目でも 1 のままになる。

| 語 | 使えない候補を詰めた場合 | 番号を固定した場合 |
| --- | --- | --- |
| ba | 0, 0 | 0, 1 |
| ab | 1, 0 | 1, 0 |
| aa | 1, 1 | 1, 1 |

`rankedChoices` は解が 0 件の枝を飛ばすので、番号を固定しても順位は変わらない。復元後は各番号をそのまま文字に変換できる。逆に文字列から順位を求めるときも、各文字を `maybeCollect` で番号に変えて `firstRank(of:)` に渡せばよい。

各文字が選択する長さ以上にあれば、どの段でも全ての文字が選べる。この場合は直積に戻る。a と b を各 100 個用意し、100 文字を選ぶ場合を 2 進の直積と照合した。

残数ごとに経路表を作るため、文字の種類が多いと状態数が急増する。特に全て異なる n 文字から n 文字を選ぶと、残りの文字の集合だけでも 2 の n 乗通りある。この場合は直接順位を求める方法が使える。

### 隣との最小差が決まっていれば、通常の組合せに戻せる

[ABC165 C](https://atcoder.jp/contests/abc165/tasks/abc165_c) の非減少列も、[ABC382 D](https://atcoder.jp/contests/abc382/tasks/abc382_d) の 10 以上離す列も、同じ変換で順位を求められる。以下では値を 0 始まりにそろえる。

| 隣との最小差 | 元の列の i 番目から引く数 | 変換後 |
| --- | --- | --- |
| 0 | −i | 同じ値が続いても 1 ずつ増える |
| 1 | 0 | もともと狭義増加列 |
| 10 | 9i | 10 離れた 2 項が 1 離れる |

隣ごとに最小差が異なる場合も、各差から 1 を引いた累積和を使えばよい。たとえば最小差が 0、2、1 なら、補正量は 0、−1、0、0 になる。

```swift
let gaps = [0, 2, 1]
let offsets = gaps.reductions(0) { $0 + $1 - 1 }
let row = [1, 1, 3, 5]  // 0..<6
let positions = zip(row, offsets).map(-)  // [1, 2, 3, 5]
let width = 6 - offsets.last!
let rank = rankCombination(of: width, positions: positions)!
let chosen = unrankCombination(of: width, taking: row.count, at: rank)!
print(zip(chosen, offsets).map(+))  // [1, 1, 3, 5]
```

隣り合う補正量の差は「最小差 − 1」なので、変換後の隣接差は必ず 1 以上になる。逆に補正量を足せば元の条件が戻る。どの列からも各位置で同じ数を引くため、最初に異なる位置の大小は変わらず、辞書順も保たれる。

この変換は非空の列で、最小差が非負かつ位置だけで決まる場合に使える。補正量や変換後の幅は Int に収まるものとする。前に選んだ値によって最小差が変わる場合は、同じ補正量を全列に使えるとは限らない。[全列挙と順位の照合](../Tests/AlgorithmsAdvanceTests/Candidates/SpacedCombinationTests.swift)

### 区間を集計する（AlgorithmsAdvance）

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

### 区間集計と境界探索を同じ走査で表す

部分木を一つずつ調べ、集計値に加えても条件を満たすならその部分木を丸ごと使う。条件を満たさないときは子に降りる。走査が返すのは、受け入れた区間の端と、そこまでの集計値の組である。

| 操作 | 走査する範囲 | 受け入れる条件 | 使う結果 |
|---|---|---|---|
| `rangeReduction(l..<r)` | 左から l..<r | 常に真 | 集計値 |
| `maxRight(from: l)` | 左から l..<n | 指定した条件 | 右端 |
| `minLeft(before: r)` | 右から 0..<r | 指定した条件 | 左端 |

`minLeft` では子を逆順にたどり、結合する引数も入れ替える。例えば「abcde」の右端から「cde」を取り出すとき、先に「de」を受け入れたら、次の「c」は左に結合する。逆順で 3 文字を受け入れた時点の位置は 3 なので、元の列の左端は 5 − 3 = 2 になる。

[文字列の全区間による検算](../Tests/AlgorithmsAdvanceTests/RankedPaths/RankedPathBoundaryTests.swift)

## BFS で深さが決まる探索（AlgorithmsAdvance）

始点から終点までの最短距離が分かれば、最短経路の探索を固定深さの問題にできる。たとえば、迷路を最短で抜ける経路のうち、指定したマスを最も多く通るものを復元できる。

[BFS で最短経路を数える、選ぶ、復元する](AlgorithmsExtra+BFS.md) では、隣接リストと盤面の例で、経路の順位と区間集計まで扱う。

## どこまで計算を省けるか

| 手元にある情報 | 選べる方法 | 先に必要な計算 |
|---|---|---|
| 次の候補を作れる | `flatReduce` | 要求されたところまで探索する |
| 同じ位置と状態なら続きが同じ | `flatReduceBlocks`、`flatReduceChoices`、`optimalChoices` | 到達する位置と状態の組ごとに候補を調べる |
| 部分木の件数と集計値を直接計算できる | [RankedPathReductions](../Sources/AlgorithmsAdvance/RankedPaths/RankedPathReductions.swift) | 問い合わせ時に必要な枝の情報を求める |
| 既に作った部分列を繰り返し連結する | [ReductionBlocks](../Sources/AlgorithmsAdvance/ReductionBlocks/ReductionBlocks.swift) | 連結ごとに長さと集計値を保存する |

たとえば 60 個の要素から選んだ**個数**だけを考える。先頭から i 個を処理した段階で、選択済み個数は 0 から i まで。同じ段の同じ個数から先は、どの要素を選んできたかによらず同じ列になる。

[この例のテスト](../Tests/AlgorithmsAdvanceTests/ReductionBlocks/FlatReduceBlocksTests.swift) では、解は 2⁶⁰ 通りあるが、遷移の呼び出しは 1 + 2 + … + 60 = 1,830 回で済む。終状態の 61 通りを含めると 1,891 状態になる。件数は `Int` に収まるが、選択済み個数の総和は 60 × 2⁵⁹ なので `Int128` を使っている。

一方、重さが 1, 2, 4, 8, … の部分和は、同じ段で合計がすべて異なる。合計を状態にすると同じ状態に合流しない。得点の総和だけを求めるなら、[BFS の得点集計](AlgorithmsExtra+BFS.md) のように合計を状態から外せる。先頭の数件だけでよければ、全状態を調べる前に止められる `flatReduce` が向いている。

区間集計は結果件数が `Int` に収まる場合に使える。空入力には初期状態が 1 件あり、途中ですべての枝が途切れた場合は `flatReduceBlocks` が `nil` を返す。`flatReduceChoices` と `optimalChoices`は件数に上限を設けるので、総数が `Int` を超えても使える。ただし、状態数や枝数まで減るわけではない。

探索途中の状態や深さが決まっていない経路については [DFS](AlgorithmsExtra+DFS.md)、接頭辞を共有する木については [Trie](AlgorithmsExtra+Trie.md) を参照。
