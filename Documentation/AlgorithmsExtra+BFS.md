# BFS で最短経路を数える、選ぶ、復元する

迷路を最短で抜けたい。最短経路が何本もあるなら、その中でできるだけ多くの印を拾いたい。幅優先探索（BFS）で最短の歩数を決めると、あとはその歩数だけ進む [固定深さの探索](AlgorithmsExtra+Search.md) として扱える。

例では `AlgorithmsExtra` と [AlgorithmsAdvance](AlgorithmsAdvance.md) をインポートする。まず各辺を 1 歩で進めるグラフを扱い、後半で費用が 0 か 1 のグラフに広げる。以下の例は上から順に実行できる。

| 欲しいもの | 操作 | 順序や条件 |
|---|---|---|
| 最短の歩数と経路数 | `distance`、`count` | 平行辺を区別して数える |
| 必ず通る頂点 | `mandatoryVertices` | 始点と終点を含む |
| 最短経路のうち第 K 経路 | `path(at:)` | 各頂点の隣接列の順に選ぶ |
| たどった辺の番号 | `choices(at:)` | 元の隣接列の添字。同じ行き先の平行辺も区別する |
| 最短経路のうち、得点が最も高いもの | [optimalPath](../Sources/AlgorithmsAdvance/ShortestPaths/ShortestPaths+Queries.swift) | 最短の歩数を先に固定し、その中で得点を比べる |
| 順位の区間に含まれる経路の得点合計 | [scoreSums](../Sources/AlgorithmsAdvance/ShortestPaths/ShortestPaths+Scores.swift) | 経路の順序は得点で並べ替えない |

## 一つの頂点に何件の到達を残すか

| 必要な情報 | 操作 | 同じ頂点に複数の経路が届いたら |
|---|---|---|
| 最寄りの出口と、そこに向かう一歩 | [breadthFirst](../Sources/AlgorithmsAdvance/BreadthFirstSearch/BreadthFirst.swift) | 最初の到達だけを残す |
| 近い順に K 個の異なる出口 | [nearestSources](../Sources/AlgorithmsAdvance/BreadthFirstSearch/NearestSources.swift) | 始点ごとに最初の到達を最大 K 件残す |
| ある終点への最短経路の数や順位 | [ShortestPaths](../Sources/AlgorithmsAdvance/ShortestPaths/ShortestPaths.swift) | 最短経路に使える辺をすべて残す |

### 複数の出口から一斉に進む

廊下の両端 0 と 4 に出口がある。どちらからも 2 歩の中央では、始点の列で先に指定した 0 が選ばれる。

```swift
let hall = [[1], [0, 2], [1, 3], [2, 4], [3]]
let visits = breadthFirst(from: [0, 4], through: 2) { hall[$0] }
for visit in visits where visit.vertex == 2 {
  print(visit.source, visit.distance, visit.parent!)  // 0 2 1
}

let exits = nearestSources(from: [0, 4], taking: 2) { hall[$0] }
print(exits[2]!.map { $0.source })    // [0, 4]
print(exits[1]!.map { $0.distance })  // [1, 3]
```

[ABC383 C 型の範囲と ABC405 D 型の矢印](../Tests/AlgorithmsAdvanceTests/BreadthFirstSearch/BreadthFirstTests.swift) は同じ探索で扱える。距離の上限を含めて数えるなら `through:` を指定する。出口への矢印を書くなら、各マスから発見元の `parent` に向ける。始点自身には親がない。有向グラフで各頂点から出口へ向かいたい場合は、辺を逆にして出口から探索する。

[異なる始点を K 個求める場合](../Tests/AlgorithmsAdvanceTests/BreadthFirstSearch/NearestSourcesTests.swift)、同じ出口に通じる道が何本あっても 1 件と数える。ある頂点に既に K 個の始点から届いていれば、後から届いた始点をそこから先へ進める必要はない。先着した K 個も同じ道を進めるからだ。各頂点の展開は最大 K 回で済む。始点によって通れる辺が変わる場合はこの前提が崩れる。

### 同じマスを別の頂点として扱う場合

縦移動と横移動を交互に使い、最初の方向を自由に選べるとする。

```text
S..
..#
..G
```

右、下と進むと中央から次は横へ進む。右は壁だ。一方、下、右と進むと同じ中央から下、右でゴールできる。マスだけで訪問済みとすると、先に調べた方向によってはこの 4 歩の解を失う。

[交互移動のテスト](../Tests/AlgorithmsAdvanceTests/BreadthFirstSearch/BreadthFirstStateTests.swift) では「マスと次の移動方向」を一つの頂点とし、開始マスで横に進む状態と縦に進む状態を二つの始点にした。どこから来たかによって次の候補が違うときは、その違いを頂点に持たせる。

## 隣接リストから最短経路を取り出す

```swift
let graph = [[1, 2], [3], [3], [4, 5], [6], [6], []]
let paths = ShortestPaths(from: 0, to: 6) { graph[$0] }!

print(paths.distance)           // 4
print(paths.count!)             // 4
print(paths.path(at: 1)!)       // [0, 1, 3, 5, 6]
print(paths.mandatoryVertices)  // [0, 3, 6]
```

この例では終点に届くことが分かっている。入力によって届かない場合は `if let` で初期化の結果を受け取る。

| 始点からの歩数 | 0 | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| 最短経路上の頂点 | 0 | 1, 2 | 3 | 4, 5 | 6 |
| 各頂点から終点までの最短経路数 | 4 | 2, 2 | 2 | 1, 1 | 1 |

0 から 1 と 2 に分かれ、3 で合流し、4 と 5 に分かれて 6 に着く。初めて 6 を見つけた時点で止めると、もう一方から 6 に届く辺を取りこぼす。そこで同じ段の頂点を最後まで調べる。

始点からの距離が 1 増える辺のうち、最短の歩数で終点に届くものだけを残す。どの最短経路も各段から必ず一つの頂点を通る。残った頂点がその段に一つしかなければ、全経路がそこを通る。

## 同じ頂点に合流しても、経路を区別できる

順位は 0 始まりで、隣接列の先頭から順に枝をたどる。頂点 0 で 1 を選ぶと残りは 2 通り。順位 2 を探すときはこの 2 通りを飛ばし、2 を選んだ先の順位 0 を探せばよい。

| 順位 | 頂点列 | 各頂点で選んだ辺の番号 |
|---|---|---|
| 0 | 0 → 1 → 3 → 4 → 6 | 0, 0, 0, 0 |
| 1 | 0 → 1 → 3 → 5 → 6 | 0, 0, 1, 0 |
| 2 | 0 → 2 → 3 → 4 → 6 | 1, 0, 0, 0 |
| 3 | 0 → 2 → 3 → 5 → 6 | 1, 0, 1, 0 |

```swift
let keys = paths.choices(at: 2)!
print(keys)                         // [1, 0, 0, 0]
print(paths.ranking!.rank(keys)!)   // 2..<3
```

辺番号は最短経路に絞る前の隣接列での位置。同じ行き先への辺が 2 本あると、頂点列が同じでも辺番号で区別できる。頂点番号の辞書順で選びたい場合は、隣接列を先に昇順に並べる。

順位から枝を選ぶと、その時点で辺番号と行き先の両方が分かる。`choices(at:)` は辺番号を、`path(at:)` は始点に続けて行き先を記録する。頂点列だけが欲しいときは、辺番号の配列を作ったり、番号から辺を探し直したりする必要がない。

## 盤面で、最短経路の中から印を多く拾えるものを選ぶ

`S` から `G` まで上下左右に進む。`#` は壁で、`*` は通ると 1 点もらえるマス。座標は（行、列）の順で、下と右を正とする。

```swift
typealias Cell = SIMD2<Int>
let grid = ["S..##", ".*.##", ".....", "##.*.", "##..G"].map { Array($0) }
let directions = [Cell(0, 1), Cell(1, 0), Cell(0, -1), Cell(-1, 0)]

let routes = ShortestPaths(from: Cell(0, 0), to: Cell(4, 4)) { v in
  directions.map { v &+ $0 }.filter {
    grid.indices.contains($0.x) && grid[$0.x].indices.contains($0.y)
      && grid[$0.x][$0.y] != "#"
  }
}!

let best = try routes.optimalPath(by: >) { _, _, next in
  grid[next.x][next.y] == "*" ? 1 : 0
}
print(routes.distance, routes.count!)  // 8 36
print(best!.score)                     // 2
print(best!.vertices)                  // 両方の印を通る最短経路の一つ
```

中央の (2, 2) を全経路が通る。そこまでと、そこから先は、それぞれ右 2 歩と下 2 歩を並べる 6 通り。印を通るのはそれぞれ 4 通りなので、全体で 6 × 6 = 36 通りのうち 4 × 4 = 16 通りが 2 点になる。

`optimalPath(at: 1, by: >)` なら 2 点を取れる経路のうち 2 番目を返す。[盤面のテスト](../Tests/AlgorithmsAdvanceTests/ShortestPaths/ShortestPathGridTests.swift) では 16 通りすべてを照合している。`by: <` でも歩数を先に固定する。歩数が増えても移動費の総額を減らしたい場合は、非負の辺コストならダイクストラ法を検討する。

## 経路を順位順に並べ、区間の得点を合計する

最初の隣接リストに戻る。頂点 1、2、4、5 に着くと、それぞれ 1、5、2、3 点を得る。4 経路の得点は順位順に 3、4、7、8 になる。

```swift
let points = [0, 1, 5, 0, 2, 3, 0]
let sums = paths.scoreSums { _, _, next in points[next] }!
print(sums.rangeReduction(1..<3)!)  // 順位 1 と 2 の得点を足して 11
```

### 合流前の得点が違っても、合流後の計算を共有できる

上の例で、頂点 3 に着くまでの得点を p とする。そこから 4 を通ると 2 点、5 を通ると 3 点を得るなら、2 経路の合計は (p + 2) + (p + 3) = 2p + 5 になる。どちらから 3 に着いても、残りの経路数 2 と得点の総和 5 は変わらない。

**枝全体の得点合計 = 合流までの得点 × 残りの経路数 + 合流後の得点の総和**

この式を使うと、合流までの得点は問い合わせの際に持ち回ればよい。[60 段の二択の例](../Tests/AlgorithmsAdvanceTests/ShortestPaths/ShortestPathScoreTests.swift) では、各段の 2 本の辺が同じ次の頂点に届き、片方だけがその桁のビットに相当する点数を持つ。全経路の得点は 0 から 2⁶⁰ − 1 まで互いに異なる。辺の採点は 120 回で済む。

ただし、そこまでの得点によって次に進める辺が変わる場合には、頂点だけでは以後の計算を決められない。

## ShortestPaths の計算量と制約

BFS が発見した頂点数を V、調べた辺数を E とする。隣接列を辺数に比例する時間で生成でき、辞書操作が平均定数時間なら、前処理の時間と必要な領域は O(V + E)。経路の復元では、選んだ経路上で各頂点の候補を順に調べる。距離だけ欲しい場合は、単純な BFS なら復元用の辺を保存せずに済む。

到達不能なら初期化が失敗する。始点と終点が同じなら 0 歩の経路が 1 本ある。経路数が `Int` を超えたときは `count`、`ranking`、`scoreSums` が `nil` になるが、`path(at:)`、`choices(at:)`、`rank(of:)` は使える。得点の区間集計では、途中の積と和も `Int128` に収まる必要がある。

### 経路の総数と、ある経路の順位は別に考えられる

各段に同じ頂点へ進む辺が 2 本ずつあれば、100 段で 2 の 100 乗通りになる。頂点列は全経路で同じなので、経路を指定するときは元の隣接列の辺番号を渡す。

```swift
let paths = ShortestPaths(from: 0, to: 100) { [$0 + 1, $0 + 1] }!
let choices = paths.choices(at: Int.max)!
print(paths.rank(of: choices) == Int.max)  // true
```

`rank(of:)` は、選んだ辺より先に並ぶ枝の件数だけを足す。選んだ枝の下に何通りあっても、その件数を順位に加える必要はない。最短経路にならない辺番号列や、順位自体が Int を超える場合は nil を返す。

一般の [CappedPaths](../Sources/AlgorithmsAdvance/RankedPaths/CappedPaths.swift) では、同じキー列が複数回現れることがある。`firstRank(of:)` は最初の 0 始まりの順位を返す。重複のない最短経路の辺番号列なら、復元してから順位を求めると元の順位に戻る。[小さな有向グラフと巨大な経路数での検算](../Tests/AlgorithmsAdvanceTests/ShortestPaths/ShortestPathsTests.swift)

## 同じ距離の頂点をまとめて処理する

[`breadthFirstLayers`](../Sources/AlgorithmsAdvance/BreadthFirstSearch/BreadthFirstLayers.swift) は、距離ごとに「頂点 → 集計値」の辞書を受け取る。次の距離で届く頂点に `send` で値を渡すと、同じ宛先の値がまとめられる。辞書の走査順によらず同じ結果になる演算を使う。

先ほどの隣接リストでは、頂点 3 に合流する 2 経路を足してから、4 と 5 にそれぞれ 2 を送る。

```swift
let counts = breadthFirstLayers(from: [0: 1], combining: +) { layer, send in
  for (v, ways) in layer {
    for w in graph[v] { send(w, ways) }
  }
}
print(counts[6]!.value)  // 4
```

経路を復元する必要がなければ、同じ距離から来た辺をすべて保存せずに済む。さらに、隣接先に規則性があれば、辺を一本ずつたどる手間も減らせる。

| 同じ距離からの移動 | まとめ方 |
|---|---|
| 同じ文字のマスへワープできる | その文字の入口の経路数を足し、出口ごとに一度だけ送る |
| 一部の辺だけ通れない | 層全体の経路数から、宛先ごとに通れない辺の分を引く |

[ABC436 D](https://atcoder.jp/contests/abc436/tasks/abc436_d) が求めるのは最小の移動回数。ここで最短経路数も求めると仮定する。同じ文字の入口 2 マスに同時に 1 通りずつ届いたとき、最初の入口からだけワープすると、出口で 1 通りを数え落とす。二つの入口を合わせてから出口を調べれば、どの出口にも 2 通り分が届く。テストでは徒歩とワープで同じマスに移れる場合も別の操作として数えている。

[ABC319 G](https://atcoder.jp/contests/abc319/tasks/abc319_g) では、未到達の頂点について、今の層から通れない辺の本数を数える。層の頂点数より少なければ到達できる。経路数を 998244353 で割った余りが 0 でも、到達できるなら `send(w, 0)` を呼ぶ。送らなければ未到達のままになる。

[二つの実装例](../Tests/AlgorithmsAdvanceTests/BreadthFirstSearch/BreadthFirstLayersTests.swift) では、ワープ先の一覧を文字ごとに一度だけ使う。補グラフでは各層で未到達の頂点を調べる。次の層でも調べることになる頂点には、今の層から少なくとも一本の禁止辺がある。したがって全層を通じた確認回数は、頂点数と禁止辺数の和に比例する範囲に収まる。

## 最短で着くのか、ちょうど K 歩で着くのか

同じ隣接列でも、過去に訪れた頂点を除くかどうかで答えが変わる。

```swift
let star = [[1, 2], [0], [0]]
let walks = (0..<4).frontierReductions(0, unit: 1) { v, _ in star[v] }
for layer in walks {
  print(layer[0, default: 0])  // 0 歩から順に 1, 0, 2, 0, 4
}
```

0 → 1 → 0 と 0 → 2 → 0 の 2 通りで始点に戻れる。もう 2 歩進めば戻り方は 4 通りになる。最短距離を求める BFS では、始点の距離は最初に 0 と決まるので、この 4 通りは残らない。

| 操作 | 同じ頂点への再訪 | 保持する情報 |
|---|---|---|
| `flatReduce` | 経路ごとに残す | 入力を使い切った状態を候補順に列挙 |
| [frontierReductions](../Sources/AlgorithmsAdvance/DynamicProgramming/FrontierReductions.swift) | 同じ段だけでまとめる | 各段の状態ごとの件数 |
| `breadthFirstLayers` | 過去の段への到達を除く | 最短距離と同距離からの集計値 |

`frontierReductions` の初期値は始点に 1 件を置いた辞書。各段で、親の件数を子に足し込んで次の辞書を作る。これは辞書を累積値にした `reductions` として書ける。[比較テスト](../Tests/AlgorithmsAdvanceTests/DynamicProgramming/FrontierReductionsTests.swift) では、各段までの `flatReduce` の結果を集計した辞書とも照合している。

手元の Swift Algorithms では初期値付きの `lazy.reductions` が現在の結果を返す前に次の段を計算した。この実装は途中で止めたときの余分な展開を避けるため、次の辞書を要求された時点で作る。辞書には列挙順や親の情報がないので、件数だけから経路を復元することはできない。

## 両側から探索して、出会った層で数える

始点と終点の両方が分かり、逆向きの移動も作れる場合は [bidirectionalBFS](../Sources/AlgorithmsAdvance/BreadthFirstSearch/BidirectionalBFS.swift) を使える。始点側からは出辺、終点側からは入辺を逆にたどる。

```swift
let incoming = [[], [0], [0], [1, 2], [3], [3], [4, 5]]
if let answer = bidirectionalBFS(
  from: 0, to: 6, through: 4,
  forward: { graph[$0] }, backward: { incoming[$0] }
) {
  print(answer.distance, answer.count!)  // 4 4
  print(answer.path)                    // 最短経路の一例
}
```

この実装では現在の層の頂点数が少ない側を一段進める。同数なら浅い側を進める。両側が初めて交わったとき、進んだ段数の和が最短距離になる。もっと短い経路があれば、その経路上で既に両側が交わっていたはずだからだ。

**経路を数えるときは、最初に見つけた共通頂点だけで止めず、その層の共通頂点をすべて調べる。** 上のグラフで切る位置を変えてみる。

| 始点からの歩数 | 合流する頂点 | 始点側の通り数 × 終点側の通り数 |
|---|---|---|
| 1 | 1 と 2 | 1 × 2 + 1 × 2 = 4 |
| 2 | 3 | 2 × 2 = 4 |
| 3 | 4 と 5 | 2 × 1 + 2 × 1 = 4 |

どこで切っても、各最短経路はその層を一度だけ通る。表の 3 行は同じ 4 経路の別々の数え方なので、行同士は足さない。

`through:` は両側の歩数の合計に対する上限。指定した歩数以内に届かなければ `nil` になる。[ABC336 F](https://atcoder.jp/contests/abc336/tasks/abc336_f) の長方形の 180 度回転はもう一度回すと元に戻るので、両方向に同じ関数を渡せる。[入力例を使ったテスト](../Tests/AlgorithmsAdvanceTests/Integration/SearchMeetingTests.swift) では上限 1 で届かず、上限 2 で届く。

返るのは経路の一例で、隣接列の順で最初とは限らない。経路数が `Int` を超えた場合も距離と一例は返り、`count` だけが `nil` になる。双方向でもグラフ全体を調べる場合がある。

### 半分全列挙でも、同じ位置で一度だけ合わせる

重さの合計を 5 にする選び方を数える。前半は 0 から選んだ重さを足し、後半は 5 から選んだ重さを引く。前半の合計と後半から見た残りが同じなら、一つの解につながる。

```swift
let weights = [0, 2, 1, 2, 0, 3]
let cut = weights.count / 2
let left = weights.prefix(cut).frontierReductions(0, unit: 1) { [$0, $0 + $1] }
let right = weights.dropFirst(cut).reversed().frontierReductions(5, unit: 1) {
  [$0, $0 - $1]
}
let a = left.reduce([Int: Int]()) { _, layer in layer }
let b = right.reduce([Int: Int]()) { _, layer in layer }
let ways = a.reduce(0) { $0 + $1.value * (b[$1.key] ?? 0) }
print(ways)  // 12
```

重さ 0 の品物も選ぶかどうかで別の解になる。前後の片方に同じ合計が何件あるかを残せば、その重複も数えられる。

双方向 BFS は最短距離が分からないので、初めて交わった層を使う。部分和は全品物を処理すると決まっているので、前半と後半を合わせてちょうど品物の個数になる層を使う。途中で同じ合計が見つかっても残りの選択を省けない。

## いつ到達を確定できるか

始点を同時に出て、どの辺も 1 歩なら、最初に見つけたときの歩数が最小になる。移動費や初期条件が異なる場合は、先に見つけた経路より安い経路があとから見つかることがある。

| 条件 | 求め方 |
|---|---|
| 始点ごとに移動できる歩数が違う | 仮想の始点を置き、初期費用の差をつけてダイクストラ法を使う |
| 特定の場所で移動可能な歩数を設定し直せる | 一度の補給で届く場所を BFS で調べ、その到達関係をもう一度 BFS でたどる |
| 各辺の費用が 0 か 1 | [zeroOneBFS](../Sources/AlgorithmsAdvance/BreadthFirstSearch/ZeroOneBFS.swift) で費用が改善した頂点を再び候補に入れる |

### 始点ごとの違いを、最初の辺の費用に移す

[ABC305 E](https://atcoder.jp/contests/abc305/tasks/abc305_e) では体力 h の警備員が距離 h までを警備する。最大体力を H として、仮想の始点から各警備員まで費用 H − h の辺を張る。そこから距離 d だけ進むと費用は H − h + d。これが H 以下になる条件は d ≤ h と一致する。既存の [dijkstra](../Tests/AtCoderLecturesTests/GraphTheory/Candidates/Dijkstra.swift) で全警備員をまとめて扱える。

### BFS の結果を次の BFS の隣接列にする

[ABC348 D](https://atcoder.jp/contests/abc348/tasks/abc348_d) では薬を使うと残りのエネルギーがその薬の値に置き換わる。そこで薬を使ったマスから、次に薬を使えるマスとゴールを探す。途中に別の薬があっても、使わずに通り過ぎてよい。

[二重の BFS の例](../Tests/AlgorithmsAdvanceTests/BreadthFirstSearch/BreadthFirstCompositionTests.swift) では、内側が盤面を 1 マスずつ進み、外側が薬から次の薬へ進む。外側で同じ薬に戻る経路があっても、その薬を使った直後の状態は毎回同じなので、戻ってくるまでの区間を省ける。到達できるかだけを問うなら、使用済みの薬をすべて状態に持たずに済む。薬ごとに盤面全体を調べる場合があるため、薬の個数が多いときは探索量に注意する。

### 歩数と費用のどちらを先に最小化するか

始点 0 から終点 3 に直接行くと費用 1。頂点 1 または 2 を経由すると費用 0 とする。さらに 1 と 2 の間も費用 0 で往復できる。

| 優先順 | 残る経路 |
|---|---|
| 歩数、次に費用 | 0 → 3 |
| 費用、次に歩数 | 0 → 1 → 3 と 0 → 2 → 3 |

前者は `ShortestPaths` に `optimalPath(by: <)` を組み合わせる。後者は [0-1 BFS と ShortestPaths の組み合わせ](../Tests/AlgorithmsAdvanceTests/BreadthFirstSearch/ZeroOneBFSTests.swift) で求める。

1. 費用 0 の移動先を両端キューの先頭、費用 1 の移動先を末尾に追加し、各頂点への最小費用 d を求める。
2. `d[v] + weight == d[w]` を満たす辺 v → w だけを残す。この時点では 1 と 2 の間の閉路も残る。
3. 残した辺を 1 歩ずつ進む BFS で、最小費用の経路のうち歩数が最小のものに絞る。これで閉路が消え、経路を数えて順位から復元できる。

この組み合わせでの辺番号は、手順 2 で絞った後の隣接列の添字になる。
