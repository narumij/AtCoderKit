# BFS で最短経路を数える、選ぶ、復元する

迷路を最短で抜けたい。最短経路が何本もあるなら、その中でできるだけ多くの印を拾いたい。幅優先探索（BFS）で最短の歩数を決めると、あとはその歩数だけ進む [固定深さの探索](AlgorithmsExtra+Search.md) として扱える。

このページの 3 つの操作は **ExperimentalTests 内の試作**。各辺を 1 歩で進めるグラフを対象とする。以下の例は同じテストターゲット内で上から順に実行できる。

| 欲しいもの | 操作 | 順序や条件 |
|---|---|---|
| 最短の歩数と経路数 | `distance`、`count` | 平行辺を区別して数える |
| 必ず通る頂点 | `mandatoryVertices` | 始点と終点を含む |
| 最短経路のうち第 K 経路 | `path(at:)` | 各頂点の隣接列の順に選ぶ |
| たどった辺の番号 | `choices(at:)` | 元の隣接列の添字。同じ行き先の平行辺も区別する |
| 最短経路のうち、得点が最も高いもの | [optimalPath](../Tests/ExperimentalTests/ShortestPaths+Queries.swift) | 最短の歩数を先に固定し、その中で得点を比べる |
| 順位の区間に含まれる経路の得点合計 | [scoreSums](../Tests/ExperimentalTests/ShortestPaths+Scores.swift) | 経路の順序は得点で並べ替えない |

## 一つの頂点に何件の到達を残すか

| 必要な情報 | 操作 | 同じ頂点に複数の経路が届いたら |
|---|---|---|
| 最寄りの出口と、そこに向かう一歩 | [breadthFirst](../Tests/ExperimentalTests/BreadthFirst.swift) | 最初の到達だけを残す |
| 近い順に K 個の異なる出口 | [nearestSources](../Tests/ExperimentalTests/NearestSources.swift) | 始点ごとに最初の到達を最大 K 件残す |
| ある終点への最短経路の数や順位 | [ShortestPaths](../Tests/ExperimentalTests/ShortestPaths.swift) | 最短経路に使える辺をすべて残す |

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

[ABC383 C 型の範囲と ABC405 D 型の矢印](../Tests/ExperimentalTests/BreadthFirstTests.swift) は同じ探索で扱える。距離の上限を含めて数えるなら `through:` を指定する。出口への矢印を書くなら、各マスから発見元の `parent` に向ける。始点自身には親がない。有向グラフで各頂点から出口へ向かいたい場合は、辺を逆にして出口から探索する。

[異なる始点を K 個求める場合](../Tests/ExperimentalTests/NearestSourcesTests.swift)、同じ出口に通じる道が何本あっても 1 件と数える。ある頂点に既に K 個の始点から届いていれば、後から届いた始点をそこから先へ進める必要はない。先着した K 個も同じ道を進めるからだ。各頂点の展開は最大 K 回で済む。始点によって通れる辺が変わる場合はこの前提が崩れる。

### 同じマスを別の頂点として扱う場合

縦移動と横移動を交互に使い、最初の方向を自由に選べるとする。

```text
S..
..#
..G
```

右、下と進むと中央から次は横へ進む。右は壁だ。一方、下、右と進むと同じ中央から下、右でゴールできる。マスだけで訪問済みとすると、先に調べた方向によってはこの 4 歩の解を失う。

[交互移動のテスト](../Tests/ExperimentalTests/BreadthFirstStateTests.swift) では「マスと次の移動方向」を一つの頂点とし、開始マスで横に進む状態と縦に進む状態を二つの始点にした。どこから来たかによって次の候補が違うときは、その違いを頂点に持たせる。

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

`optimalPath(at: 1, by: >)` なら 2 点を取れる経路のうち 2 番目を返す。[盤面のテスト](../Tests/ExperimentalTests/ShortestPathGridTests.swift) では 16 通りすべてを照合している。`by: <` でも歩数を先に固定する。歩数が増えても移動費の総額を減らしたい場合は、非負の辺コストならダイクストラ法を検討する。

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

この式を使うと、合流までの得点は問い合わせの際に持ち回ればよい。[60 段の二択の例](../Tests/ExperimentalTests/ShortestPathScoreTests.swift) では、各段の 2 本の辺が同じ次の頂点に届き、片方だけがその桁のビットに相当する点数を持つ。全経路の得点は 0 から 2⁶⁰ − 1 まで互いに異なる。辺の採点は 120 回で済む。

ただし、そこまでの得点によって次に進める辺が変わる場合には、頂点だけでは以後の計算を決められない。

## ShortestPaths の計算量と制約

BFS が発見した頂点数を V、調べた辺数を E とする。隣接列を辺数に比例する時間で生成でき、辞書操作が平均定数時間なら、前処理の時間と必要な領域は O(V + E)。経路の復元では、選んだ経路上で各頂点の候補を順に調べる。距離だけ欲しい場合は、単純な BFS なら復元用の辺を保存せずに済む。

到達不能なら初期化が失敗する。始点と終点が同じなら 0 歩の経路が 1 本ある。経路数が `Int` を超えたときは `count`、`ranking`、`scoreSums` が `nil` になるが、`path(at:)` と `choices(at:)` は使える。 得点の区間集計では、途中の積と和も `Int128` に収まる必要がある。
