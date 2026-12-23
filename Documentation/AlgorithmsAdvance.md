# AlgorithmsAdvance — 探索の途中結果を使う

[AlgorithmsExtra](AlgorithmsExtra.md) は列の選び方と集計を扱う。AlgorithmsAdvance は探索中にどの情報を残すかを扱う。たとえば、同じ合計になる選び方を数えるときと、そのうち一つを復元するときでは、必要な情報が違う。

このパッケージ内で使うには、利用側のターゲットの依存に `AlgorithmsExtra` と `AlgorithmsAdvance` を追加する。それぞれ `import AlgorithmsExtra` と `import AlgorithmsAdvance` で読み込む。

順列・組合せ・直積を列挙せずに順位から取り出すには、`AlgorithmsAdvance` の [rankedPermutations、rankedCombinations、rankedProduct](AlgorithmsExtra+Search.md) を使う。これらが返す `RankedPaths` も同じモジュールにある。

## 組合せ・順列を集計する

| 目的 | 書き方 | 結果 |
|---|---|---|
| 2 個選んで和を求める | `Array([1, 2, 4].reduceCombinations(ofCount: 2, 0, +))` | [3, 5, 6] |
| 異なる位置から 2 桁を選んで数を作る | `Array([1, 2, 3].reducePermutations(ofCount: 2, 0) { $0 * 10 + $1 })` | [12, 13, 21, 23, 31, 32] |
| 同じ数字の並びを一度ずつ使う | `Array([1, 1, 2].reduceUniquePermutations(ofCount: 2, 0) { $0 * 10 + $1 })` | [11, 12, 21] |

`reduceCombinations` と `reducePermutations` は要求された分を順に計算する。`reducePermutations` は `ofCount:` を省くと全要素を使う。同じ値でも位置が違えば別の選択として扱う。

`reduceUniquePermutations` は値の初出順に候補を調べ、同じ値の並びを一度だけ集計する。異なる並びの集計結果が同じなら、結果には両方が残る。

## 直積の右の列を作り直す

右の列を繰り返し走査できるなら `product(left, right)` を使う。一度しか走査できない場合は `restarting:` に毎回新しい列を返す処理を渡す。

| 目的 | 書き方 | 結果 |
|---|---|---|
| 左の要素ごとに右の列を作り直す | `product(1...2, restarting: { 3...4 })` | (1, 3), (1, 4), (2, 3), (2, 4) |

## 直積を一段ずつ集計する

[`productReductions`](../Sources/AlgorithmsAdvance/Enumeration/ProductReductions.swift) は、先頭から使う軸を一つずつ増やし、各段で作れる値を配列で返す。

```swift
import AlgorithmsAdvance

let digits = [[1, 2], [3, 4]]
let layers = digits.productReductions(0) { $0 * 10 + $1 }
print(Array(layers))  // [[0], [1, 2], [13, 14, 23, 24]]
```

最初の配列には初期値だけが入る。候補のない軸に出会うと、その段以降は空配列が続く。最後の段だけが必要なら AlgorithmsExtra の `reduceProduct` を使う。各経路の履歴を取り出す `flatReductions` では、最初の経路は `[0, 1, 13]` になる。

## 深さ優先探索の訪問順

AlgorithmsAdvance の [`flatten(tree:_:)`](../Sources/AlgorithmsAdvance/DepthFirstSearch/Flatten.swift) は根から行きがけ順に全状態を返す。途中で途切れた枝も含む。深さを制限するには `(0..<k).lazy.flatten(tree: initial, step)`、行き止まりまで進むには `(0...).lazy.flatten(tree: initial, step)` を使う。[完走した経路との比較](AlgorithmsExtra+DFS.md)も参照。

## 同じ深さの枝が同じ件数を持つとき

直積の各軸の長さが 4、3、2 なら、最初の選択肢は 4 個あり、どれを選んでも残りは 3 × 2 = 6 通りになる。4 個から 3 個を選んで並べる順列でも、最初の要素を決めた後は 6 通りになる。

| 操作 | 各段の候補数 | 末尾 0、1、2、3 段の件数 |
|---|---|---|
| `rankedProduct([4, 3, 2])` | 4、3、2 | 1、2、6、24 |
| `rankedPermutations(of: 4, taking: 3)` | 4、3、2 | 1、2、6、24 |

0 始まりの順位 7 はどちらも最初の選択肢のうち 2 番目に入る。先頭の 6 通りを飛ばすと残りの順位は 1。直積では次の軸をそのまま使い、順列では選んだ要素を除いて次の候補を作る。[実装](../Sources/AlgorithmsAdvance/Ranking/RankedEnumeration.swift)では、末尾から候補数を掛けた履歴だけを共有する。

`rankedPermutations` は各枝に選択済みの位置だけを持つ。たとえば 10,000 個から 2 個選ぶ場合、最初の枝に必要なのは選んだ位置 1 個で済む。
ただし、各段で兄弟の枝をまとめて作る。大きな集合で一つの順位や順列だけを求めるなら、[rankPermutation と unrankPermutation](AlgorithmsExtra+Search.md) を使えば兄弟の枝を作らずに済む。

組合せでは、同じ深さでも枝ごとに件数が違う。例えば 0〜3 から 2 個を昇順に選ぶと、最初に 0 を選べば続きは 3 通り、1 なら 2 通り、2 なら 1 通りになる。

## 同じ状態に合流するとき

```swift
import AlgorithmsExtra
import AlgorithmsAdvance

let weights = [3, 7, 2, 5]
func step(_ sum: Int, _ weight: Int) -> [Int] { [sum, sum + weight] }

let sums = weights.lazy.flatReduce(0, step)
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

復元と区間集計は、同じ入力位置・同じ状態から先の結果を一度だけ計算する。この部分を内部の [foldSuffixes](../Sources/AlgorithmsAdvance/DynamicProgramming/FoldSuffixes.swift) で共有する。同じ状態へ進む候補が二つあれば、結果は二度使う。過去の選択によって次の候補が変わるなら、その違いを状態に含める必要がある。

### 一度調べた選択肢を、順位と復元の両方に使う

上の `weights` と `step` で、合計 10 の選び方を何度も調べる場合は `rankedChoices` で経路表を作っておく。

```swift
if let paths = try weights.rankedChoices(0, step, accepting: { $0 == 10 }) {
  print(paths.unrank(0)!)                     // [1, 0, 1, 1]
  print(paths.unrank(1)!)                     // [1, 1, 0, 0]
  print(paths.firstRank(of: [1, 1, 0, 0])!)   // 1
}
```

候補番号は各段の元の並びを指す。たとえば 3 通りのうち真ん中の候補が落ちても、残る番号は 0 と 2 のまま。終状態が同じでも、そこに至る選び方は区別できる。

| 問い | 一つの順位を復元する | 経路表を保存して往復する |
| --- | --- | --- |
| 条件を満たす選び方 | `flatReduceChoices` | `rankedChoices` |
| 条件を満たし得点も最適な選び方 | `optimalChoices` | `rankedOptimalChoices` の `paths` |

経路表を作るときにだけ遷移と得点を計算する。到達状態数 V、調べた候補数 E とし、ハッシュや演算が平均定数時間なら構築は平均 O(V + E) 時間。検索は経路上で調べた枝数と経路長に比例する。解がなければ表は nil。各枝の件数は Int.max + 1 で打ち切れるので、総数が Int を超えても Int に収まる順位を検索できる。

### 一つの順位だけを復元するときに省けること

順位は 0 から数える。たとえば順位 2 を復元するとき、最初の枝に解が 2 件、次の枝に 5 件あれば、答えは次の枝の先頭にある。その先の枝を経路表に残す必要はない。どの枝に進んでも、残りの順位は 2 以下になる。

そこで、順位 `k` を指定すると、各状態で先頭の `k + 1` 件を復元できるところまで枝を残す。初期状態からたどれなくなった枝も表から外す。到達する状態自体はすべて調べる。

`optimalChoices` では、同点の解が十分に集まっても、後の枝で最高得点が更新されるかもしれない。最後まで得点を比べ、よりよい枝が見つかるたびに、それまで残した候補を入れ替える。

### 違う状態から同じ番号列を復元できるとき

たとえば最初の選択で A、B、C のどれかに進み、残りの候補番号列が次のようになるとする。

| 現在の状態 | 残りの候補番号列（順位順） |
| --- | --- |
| A | `[0, 0]`、`[0, 2]` |
| B | `[0, 0]`、`[0, 2]` |
| C | `[0, 0]`、`[0, 1]` |

A と B は、残りの順位が 1 ならどちらも `[0, 2]` を返す。C も 2 通りあるが、順位 1 の答えが違う。
[経路表](../Sources/AlgorithmsAdvance/Choices/ChoiceTable.swift)では終端から順に、元の候補番号、子の行、件数が順番まで一致する行を共有する。
A と B に入る最初の枝は両方残るので、全体では 6 通りのままになる。

最適な経路を求める場合、親は各枝の得点と、その先の最適得点を足して比較する。
A と B で最適得点が違っても、同点を含めて残った番号列が一致すれば復元用の行は共有できる。
[得点が 9 + 1 と 8 + 2 で同点になる例](../Tests/AlgorithmsAdvanceTests/Choices/OptimalChoicesTests.swift)では、どちらの枝からも最後に候補 0 を選ぶ。

この共有は各状態の続きを計算した後に行う。調べる状態数は変わらず、構築中には行を照合する辞書が必要になる。
区間集計の [flatReduceBlocks](../Sources/AlgorithmsAdvance/ReductionBlocks/FlatReduceBlocks.swift) では、左右の列の番号が順に一致する連結を再利用する。
合計が等しいだけでは、途中で切った区間の答えまで等しいとは限らない。

[ABC322 E の検算](../Tests/AlgorithmsAdvanceTests/Choices/OptimalChoicesTests.swift)では、目標を達成する最小費用のプランを同点も含めて全探索と照合した。[集合分割の検算](../Tests/AlgorithmsAdvanceTests/Integration/SelectionCompressionTests.swift)では、新しい組を作るか既存の組に入るかの履歴を、使用済みの組数だけで管理している。

## 次の候補を決める情報と、最後に返す情報

[集合分割](../Sources/AlgorithmsAdvance/Enumeration/PartitionLabels.swift)で、すでに 0、1、0 と組番号を付けたとする。次の要素を入れる先は既存の 0、1 と、新しく作る 2 の三つ。履歴が 0、0、1 の場合も候補は同じになる。

```swift
let paths = (0..<4).lazy.flatTransduce(0) { groups, _ in
  (0...groups).lazy.map { label in
    (label == groups ? groups + 1 : groups, label)
  }
}
```

次の候補を決めるには現在の組数だけあればよい。一方、最後に分け方を返すには各段で選んだ組番号が要る。`paths` の各要素は `accumulator` が組数、`outputs` が組番号の列になる。候補の上限は毎段 O(1) 時間で決まる。長さ n の組番号列を一つ出力する時間は O(n)。

組ごとに参加者の相性を調べる場合は、同じ組数でも次に入れる組が異なる。組数だけでよいのは、次の候補が組の中身に依存しないときに限る。[履歴を使う実装との比較](../Tests/AlgorithmsAdvanceTests/Integration/SelectionCompressionTests.swift)

## 経路を区別する情報と、続きを共有する条件

同じ頂点に着く 3 本の辺の得点を −1、2、2 とする。到着した後の候補が同じなら、続きを一度だけ計算できる。ただし最大得点を取る 2 本は別々に数える。辺番号を返すときは元の 1、2 の順を保つ。

[optimalChoices](../Sources/AlgorithmsAdvance/Choices/OptimalChoices.swift) は入力位置と状態をメモのキーにする。各辺の得点は子を調べに行くときに記録し、戻ってきたときに子の結果と同じ順で組み合わせる。得点をキーに含めず、同じ行き先の辺も一つにまとめずに済む。[平行辺の検算](../Tests/AlgorithmsAdvanceTests/Choices/OptimalChoicesTests.swift)

### 全経路が同点になる例

頂点に値を付け、各辺の得点を到着点の値から出発点の値を引いたものとする。頂点の値が 0 → 3 → 1 なら 3 − 2 = 1、0 → 0 → 1 なら 0 + 1 = 1 になる。どの経路でも途中の値が打ち消し合う。

始点と終点を固定すれば、全経路が同点になる。このとき、同じ候補順と終端条件を使う `optimalChoices` と `flatReduceChoices` は、同じ順位に対して同じ候補番号列を返す。終点が複数あり、終点ごとに値が違えばこの対応は崩れる。[行き止まりと重複辺を含む検算](../Tests/AlgorithmsAdvanceTests/Integration/ExtraAdvanceTests.swift)

## 経路が途中で途切れたとき、何が分かるか

辞書順に `a, aa, aa, ac, b` が並んでいるとする。`abx` を探すと、最初の `a` で終わる 1 語と、次の文字が `a` の 2 語を飛ばす。次の枝は `c` なので、残りの `x` を読まなくても答えが決まる。

| 操作 | 結果 | 理由 |
| --- | --- | --- |
| `ranking.rank("abx")` | `nil` | その語は登録されていない |
| `bisectLeft("abx")` と `bisectRight("abx")` | ともに 3 | 先に並ぶ語が 3 個ある |
| `prefixRange("abx")` | `3..<3` | 挿入位置は 3 で、一致する語はない |

どちらの探索も [Trie の経路検索](AlgorithmsExtra+Trie.md) と同じく、入力を `maybeReduce` でたどる。完全一致だけを調べるときは、途中で失敗すれば順位も捨てられる。辞書順で挿入位置を求めるときは、飛ばした件数を畳み込みの外に残す。逆に `unrank` では入力のキー列がなく、残りの順位から次のキーを一つずつ決める。

## 幅優先探索で、同じ頂点を何度受け入れるか

| 操作 | 新しい到達を受け入れる条件 | 結果の取り出し方 |
|---|---|---|
| `breadthFirst` | その頂点への初回だけ | 次を要求するまで直前の頂点を展開しない |
| `nearestSources` | その頂点では未登録の始点で、登録数が k 未満 | 到達可能な頂点ごとに最大 k 件を返す |

どちらも距離順に到達を処理する。同距離なら始点の順、次に隣接列の順を使う。単位コストで、始点によって通れる辺が変わらない場合、`taking: 1` なら両者の始点・距離・親が一致する。[重複する始点と平行辺での検算](../Tests/AlgorithmsAdvanceTests/BreadthFirstSearch/NearestSourcesTests.swift)

## 操作を選ぶ

| 問い | 使うもの |
|---|---|
| 最適値を達成する選び方や、列挙結果の区間を求めたい | [全探索から DP へ](AlgorithmsExtra+Search.md) |
| 最短距離や経路を求めたい | [幅優先探索](AlgorithmsExtra+BFS.md) |
| 共通の先頭部分を持つ列をまとめたい | [Trie](AlgorithmsExtra+Trie.md) |

[総数を計算せず、直積の分位点を取り出す](AlgorithmsAdvance+Quantiles.md)では、順位そのものが Int に収まらない場合を扱う。

[AtCoder 12問で見る列挙と復元](AlgorithmsAdvance+ContestReview.md)では、順位の選択、添字の合成、辞書順の復元、出現位置の指定を扱う。
