# CheatCoder

競プロで何度も書く処理を、日本語の名前で呼び出せるようにしています。例えば、連続する同じ値を数えるときは次のように書けます。

```swift
let a = [1, 1, 3, 1]
let runs = a.ランレングス圧縮()  // [(1, 2), (3, 1), (1, 1)]
```

日本語名は補完で探せます。非推奨の警告に表示される英語名へは、Fix-it がある場合はそのまま置換できます。表には式を書き換える例も含めました。

日本語名の定義は Sources/CheatCoder にあります。提出するときは各節のリンクから実装と依存先を確認してください。


## 盤面とグラフ

[Graph.swift](../../Sources/CheatCoder/Graph/Graph.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `隣接リスト(count: n, edges: edges, directed: false)` | `adjacencyList(count: n, edges: edges, directed: false)` | 頂点は0始まり。有向ならtrue |
| `重み付き隣接リスト(count: n, weightedEdges: e, directed: false)` | `adjacencyList(count: n, weightedEdges: e, directed: false)` | (始点, 終点, 重み) から作る。無向なら逆向きも同じ重み |

### SwiftGrid の日本語名

`import CheatCoder` と `import SwiftGrid` で[日本語名](../../Sources/CheatCoder/Grid/Grid.swift)を使える。
以下では `grid` は `Grid`、`p` は `Grid.Position`、`mask` は `grid.masked("#")` とする。
`p.四近傍` は盤面外も含む移動先の座標を返す。マスク内に限る場合は `mask.fourNeighbors(of: p)` を使う。

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `grid.転置()` | `grid.transposed()` | 行と列の入れ替え |
| `grid.右90度回転()` | `grid.rotatedClockwise()` | 時計回りに90度回転 |
| `grid.左90度回転()` | `grid.rotatedCounterclockwise()` | 反時計回りに90度回転 |
| `grid.上下反転()` | `grid.flippedVertically()` | 行の順序を反転 |
| `grid.左右反転()` | `grid.flippedHorizontally()` | 列の順序を反転 |
| `p.四近傍` | `p.fourNeighbors` | 上下左右の座標（上・左・右・下の順） |
| `p.八近傍` | `p.eightNeighbors` | 上下左右と斜めの座標（左上から行順） |
| `p.斜め四近傍` | `p.diagonalNeighbors` | 斜めの座標（左上・右上・左下・右下の順） |
| `mask.座標列挙()` | `mask.coordinates()` | マスクが true の座標を行順に列挙 |
| `mask.外接矩形()` | `mask.boundingBox()` | マスクが true のマスを囲む最小の長方形。空なら nil。 |
| `mask.配置列挙(height: 4, width: 4)` | `mask.placements(height: 4, width: 4)` | 向きを保ったまま指定の大きさに収まる全配置 |
| `mask.連結成分分解()` | `mask.connectedComponents()` | 上下左右につながるマスごとに分けたマスクの配列 |
| `mask.塗りつぶし(from: p)` | `mask.floodFill(from: p)` | 始点から上下左右にたどれるマスのマスク。始点が範囲外または false なら空。 |

### 盤面をグラフとして使うとき

壁以外を歩く場合は、次のように書くと S と G も通れる。

```swift
let graph = GridGraph(cells, wall: "#")
let path = graph.shortestPath(from: start, to: goal)
```

グラフには AtCoderLectures、盤面とマスクには SwiftGrid を追加する。

| 操作 | 書き方 |
|---|---|
| [SwiftGrid で選択したマスの外接矩形](../../Sources/SwiftGrid/SwiftGrid.swift) | `grid.masked("#").boundingBox()` |
| [上下左右でつながる領域](../SwiftGridTests/GridGraphTests.swift) | `GridGraph(grid.masked("#")).connectedComponents()` |
| [壁以外を歩く最短距離](../../Sources/AtCoderLectures/GraphTheory/GraphTypes/GridGraph.swift) | `GridGraph(grid.masked("#").inverted()).distance(from: start, to: goal)` |
| [重みなしグラフの最短経路を復元](../../Sources/AtCoderLectures/GraphTheory/GraphAlgorithms/SearchResults.swift) | `g.bfs(from: s).path(to: t)` |

## SwiftGraph の配列操作

`CheatCoder` と `SwiftGraph` をインポートする。重み付き隣接リストには、各辺をラベルなしの組 `(行き先, 重み)` で持つ配列を使う。

```swift
import CheatCoder
import SwiftGraph

let edges = [(0, 1, 4), (0, 2, 1), (2, 1, 2)]
let g = edges.重み付き隣接リスト(vertexCount: 3, directed: true)
let result = g.ダイクストラ法(from: 0)
let path = result.path(to: 1)  // [0, 2, 1]
```

### 隣接リスト

| 日本語名 | 英語名 | 用途 |
| --- | --- | --- |
| `g.最短距離(from: 0)` | `g.distances(from: 0)` | 各頂点までの最小辺数。未到達は nil |
| `g.最短距離(fromAnyOf: [0, 1])` | `g.distances(fromAnyOf: [0, 1])` | いずれかの始点からの最小辺数 |
| `g.幅優先探索(from: 0, maxDepth: 2)` | `g.breadthFirstOrder(from: 0, maxDepth: 2)` | 指定した深さまでの訪問順 |
| `g.幅優先探索の親(from: 0)` | `g.breadthFirstParents(from: 0)` | 始点と未到達の頂点の親は nil |
| `g.最短経路数(from: 0, modulus: 1009)` | `g.shortestPathCounts(from: 0, modulus: 1009)` | 多重辺を区別した経路数を正の法で割った余り |
| `g.深さ優先探索(from: 0)` | `g.depthFirstOrder(from: 0)` | 訪問順と各部分木の範囲 |
| `g.二部グラフ判定()` | `g.bipartitions()` | 無向グラフの成分ごとの二色分け。できなければ nil |
| `g.奇閉路()` | `g.oddCycle()` | 無向グラフの奇閉路を一つ。なければ nil |
| `g.トポロジカルソート()` | `g.topologicalOrder()` | 有向辺に沿う頂点順。閉路があれば nil |
| `g.辞書順最小トポロジカルソート()` | `g.lexicographicallyFirstTopologicalOrder()` | 辞書順最小の頂点順。閉路があれば nil |
| `g.強連結成分分解()` | `g.stronglyConnectedComponents()` | 有向グラフの強連結成分を ACL で求める |

### 辺リスト

| 日本語名 | 英語名 | 用途 |
| --- | --- | --- |
| `edges.隣接リスト(vertexCount: 3, directed: false)` | `edges.adjacencyList(vertexCount: 3, directed: false)` | 辺の入力順を保った隣接リスト |
| `edges.連結成分分解(vertexCount: 3)` | `edges.connectedComponents(vertexCount: 3)` | 無向グラフの連結成分。孤立点も含む |
| `edges.閉路判定(vertexCount: 3)` | `edges.hasUndirectedCycle(vertexCount: 3)` | 無向グラフに閉路があるか |
| `edges.橋と関節点(vertexCount: 3)` | `edges.lowlink(vertexCount: 3)` | 橋の辺番号、関節点、各頂点を除いた後の連結成分数 |
| `weightedEdges.重み付き隣接リスト(vertexCount: 3, directed: false)` | `weightedEdges.adjacencyList(vertexCount: 3, directed: false)` | 行き先と重みの組を並べた隣接リスト |
| `weightedEdges.クラスカル法(vertexCount: 3)` | `weightedEdges.minimumSpanningTree(vertexCount: 3)` | 無向グラフの最小全域木の総重みと辺番号。非連結なら nil |
| `weightedEdges.ベルマンフォード法(vertexCount: 3, from: 0)` | `weightedEdges.bellmanFord(vertexCount: 3, from: 0)` | 負辺を許す最短距離。下限がない頂点は unbounded が true |

### 重み付き隣接リスト

| 日本語名 | 英語名 | 用途 |
| --- | --- | --- |
| `weighted.ダイクストラ法(from: 0)` | `weighted.shortestPaths(from: 0)` | 非負の重みでの最短距離と経路復元 |
| `weighted.最短距離(from: 0)` | `weighted.distances(from: 0)` | 非負の重みでの距離のみ。未到達は nil |

### 隣接行列

| 日本語名 | 英語名 | 用途 |
| --- | --- | --- |
| `matrix.ワーシャルフロイド法(infinity: Int.max)` | `matrix.allPairsDistances(infinity: Int.max)` | 負閉路のないグラフの全点対最短距離 |
| `matrix.ワーシャルフロイド法の各段階(infinity: Int.max)` | `matrix.allPairsDistanceStages(infinity: Int.max)` | 初期行列を含めて遅延列挙 |

### 後続配列

| 日本語名 | 英語名 | 用途 |
| --- | --- | --- |
| `next.閉路上の頂点()` | `next.cycleVertices()` | 閉路上の頂点を番号順に列挙 |
| `next.閉路列挙()` | `next.cycles()` | 各閉路を最小番号の頂点から遷移順に列挙 |
| `next.遷移先(of: 0, steps: 2)` | `next.successor(of: 0, steps: 2)` | 指定回数だけ進んだ頂点 |
| `next.到達可能頂点数()` | `next.reachableCounts()` | 各頂点から自身を含めて到達できる頂点数 |
| `next.軌道(from: 0)` | `next.orbit(from: 0)` | 閉路に入る前の列と閉路の一周分 |

### 親配列

| 日本語名 | 英語名 | 用途 |
| --- | --- | --- |
| `parents.子一覧()` | `parents.children()` | 各頂点の子を番号順に列挙 |
| `parents.根までの経路(from: 0)` | `parents.pathToRoot(from: 0)` | 指定した頂点から根までの経路 |
| `parents.深さ()` | `parents.depths()` | 根の深さを 0 とした各頂点の深さ |
| `parents.祖先クエリ()` | `parents.ancestorQueries()` | 祖先、最小共通祖先、頂点間距離の問い合わせを準備 |

## AtCoderLectures の重み付きグラフ

[日本語の別名](../../Sources/CheatCoder/Graph/WeightedGraph.swift)は AtCoderLectures のグラフに付けている。

```swift
import AtCoderLectures
import CheatCoder

let g = WeightedGraph(vertexCount: 3, undirectedEdges: [(0, 2, 9), (0, 1, 2), (1, 2, 1)])
let search = g.ダイクストラ法(from: 2)
let path = search.path(to: 0)  // [2, 1, 0]
let tree = g.クラスカル法()  // 重み3、辺番号 [2, 1]
```

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `g.ダイクストラ法(from: s)` | `g.dijkstra(from: s)` | 非負の重み。有向なら `WeightedDirectedGraph(vertexCount: n, edges: edges)` を使う。到達できない頂点の距離は nil |
| `g.クラスカル法()` | `g.minimumSpanningTree()` | 無向グラフの最小全域木。非連結なら nil |

提出用に単体でコピーするときは、遷移を自分で書ける [Dijkstra.swift](../AtCoderLecturesTests/GraphTheory/Candidates/Dijkstra.swift) と、辺の順番と採用時の処理を指定できる [Kruskal.swift](../AtCoderLecturesTests/GraphTheory/Candidates/Kruskal.swift) もある。

## 全点対最短路

[WarshallFloyd.swift](../../Sources/CheatCoder/Graph/WarshallFloyd.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `ワーシャルフロイド法(d, infinity: inf)` | `warshallFloyd(d, infinity: inf)` | 全頂点を経由候補にした距離行列 |
| `ワーシャルフロイド法の各段階(d, infinity: inf)` | `warshallFloydStages(d, infinity: inf)` | 経由候補を増やす途中の距離行列 |

## 全探索と順列

[Enumeration.swift](../../Sources/CheatCoder/Enumeration/Enumeration.swift) · [EnumerationReduce.swift](../../Sources/CheatCoder/Enumeration/EnumerationReduce.swift) · [Subsets.swift](../../Sources/CheatCoder/Enumeration/Subsets.swift) · [RepeatedPermutations.swift](../../Sources/CheatCoder/Enumeration/RepeatedPermutations.swift) · [Pairs.swift](../../Sources/CheatCoder/Enumeration/Pairs.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `直積(a, b)` | `product(a, b)` | 2列から1個ずつ選ぶ |
| `a.組合せ(ofCount: k)` | `a.combinations(ofCount: k)` | 要素をk個選ぶ |
| `a.組合せ(ofCount: 0...)` | `a.combinations(ofCount: 0...)` | 値の全部分集合を列挙する。空集合を除くなら `1...` |
| `a.全ペア()` | `a.pairs()` | 異なる位置の2要素をタプルで返す |
| `a.添字の組合せ(ofCount: k)` | `a.indexCombinations(ofCount: k)` | 同じ値を位置で区別する |
| `a.部分集合集計(0, +)` | `a.reduceSubsets(0, +)` | 各部分集合の和。選択した位置のビットマスクを添字にする |
| `a.組合せ集計(ofCount: k, 0, +)` | `a.reduceCombinations(ofCount: k, 0, +)` | k 個選んだ和を添字の辞書順に列挙する |
| `a.全部分集合()` | `a.allSubsets()` | 空集合を含む添字の組 |
| `a.ビット全探索()` | `a.bitMasks()` | 部分集合を整数で列挙する |
| `mask.部分マスク列挙()` | `mask.submasks()` | mask自身から0まで |
| `a.全連続部分列()` | `a.allSubarrays()` | 空を除き短い順に列挙する |
| `a.順列()` | `a.permutations()` | 同じ値も別の位置として並べる |
| `a.重複順列(ofCount: k)` | `a.repeatedPermutations(ofCount: k)` | 同じ位置を繰り返し選べる長さ k の列を列挙する |
| `a.重複を除いた順列()` | `a.uniquePermutations()` | 同じ並びを一度だけ返す |
| `p.逆順列()` | `p.inversePermutation()` | 0始まりの順列の逆写像 |
| `a.円環の隣接ペア()` | `a.circularAdjacentPairs()` | 末尾と先頭も組にする |

## 個数と判定

[Counting.swift](../../Sources/CheatCoder/Collections/Counting.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.条件を満たす個数(where: ok)` | `a.count(where: ok)` | 条件に合う要素を数える |
| `a.出現回数(x)` | `a.count(x)` | xだけを数える |
| `a.頻度表()` | `a.frequencies()` | 値ごとの個数を求める |
| `a.回文判定()` | `a.isPalindrome()` | 前後から読んで同じか調べる |

## 連続する値

[RunLengthEncoding.swift](../../Sources/CheatCoder/Collections/RunLengthEncoding.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.ランレングス圧縮()` | `a.runLengthEncoded()` | 連続する同じ値を値と個数の組にする |

## 位置と順序

[Positions.swift](../../Sources/CheatCoder/Collections/Positions.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.出現位置表()` | `a.positions()` | 値ごとに添字をすべて集める |
| `a.初出位置()` | `a.firstPositions()` | 値ごとの最初の添字 |
| `a.最終出現位置()` | `a.lastPositions()` | 値ごとの最後の添字 |
| `a.最小最大位置()` | `a.minAndMaxIndices()` | 最小値と最大値の添字 |
| `a.重複除去()` | `a.uniqued()` | 初出順に一度ずつ取り出す |
| `a.座標圧縮()` | `a.compressedRanks()` | 同じ値に同じ順位を付ける。最小は0 |
| `a.単調非減少区間()` | `a.nondecreasingRuns()` | 値が小さくなるところで区切る |
| `a.転倒数()` | `a.inversionCount()` | 左の値が右より大きい組の数 |

## 列の操作

[CollectionOperations.swift](../../Sources/CheatCoder/Collections/CollectionOperations.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `ローリングハッシュ(s.utf8)` | `RollingHash(s.utf8)` | [連続部分列のハッシュ](../../Sources/AtCoderAdditionals/RollingHash.swift)をバイト単位の範囲で求める |
| `a.連番付き列挙()` | `a.enumerated()` | スライスでも0から数える |
| `a.添字付き列挙()` | `a.indexed()` | 元の添字で要素を参照する |
| `a.隣接ペア()` | `a.adjacentPairs()` | 隣り合う2要素を組にする |
| `a.固定長スライド窓(ofCount: k)` | `a.windows(ofCount: k)` | 長さkの窓を1つずつずらす |
| `a.分割(ofCount: k)` | `a.chunks(ofCount: k)` | k個ずつ区切る。最後はk個未満でもよい |
| `a.繰り返し(times: k)` | `a.cycled(times: k)` | 列全体をk回繰り返す |
| `a.間引き(by: k)` | `a.striding(by: k)` | 先頭からk刻みで拾う |
| `a.末尾の連続部分(while: ok)` | `a.suffix(while: ok)` | 末尾から条件が続く範囲を取る |
| `a.二分割(by: ok)` | `a.partitioned(by: ok)` | 条件が偽の列と真の列を返す |
| `a.安定二分割(by: ok)` | `a.stablePartition(by: ok)` | 順序を保って元の列を並べ替え、境界を返す |
| `a.巡回シフト(toStartAt: i)` | `a.rotate(toStartAt: i)` | 添字iの要素が先頭になるように並べ替える |
| `a.最小最大値()` | `a.minAndMax()` | 空ならnil |
| `a.上位(count: k)` | `a.max(count: k)` | 大きい方からk個を選び昇順で返す |
| `a.下位(count: k)` | `a.min(count: k)` | 小さい方からk個を選び昇順で返す |
| `a.全要素一致判定()` | `a.allEqual()` | すべて同じ値か調べる |
| `a.降順ソート()` | `a.sorted(by: >)` | 大きい順に並べる |

## 累積と差分

[PrefixReductions.swift](../../Sources/CheatCoder/RangeQuery/PrefixReductions.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.累積和()` | `a.prefixSum()` | 先頭に0を置く。区間和は `s[r] - s[l]` |
| `a.累積XOR()` | `a.prefixXOR()` | 先頭に0を置く。区間XORは `s[r] ^ s[l]` |
| `a.累積最小値()` | `a.prefixMinima()` | 各位置までの最小値 |
| `a.累積最大値()` | `a.prefixMaxima()` | 各位置までの最大値 |
| `a.隣接差分()` | `a.adjacentDifferences()` | 次の値から手前の値を引く |
| `二次元累積和(g)` | `g.prefixSum()` | 長方形の和を求める準備 |
| `三次元累積和(v)` | `v.prefixSum()` | 直方体の和を求める準備 |
| `p.ダブリング(levels: k)` | `p.doublingTable(levels: k)` | 第i行に2のi乗回後の移動先を並べる |

## 区間の更新と集計

[RangeQueries.swift](../../Sources/CheatCoder/RangeQuery/RangeQueries.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `いもす法(ranges, count: n)` | `imos(ranges, count: n)` | 各半開区間に1を足す |
| `いもす法(updates, count: n)` | `imos(updates, count: n)` | `(区間, 加算値)` を渡す |
| `二次元いもす法(rects, height: h, width: w)` | `imos(rects, height: h, width: w)` | 各長方形に1を足す |
| `二次元いもす法(updates, height: h, width: w)` | `imos(updates, height: h, width: w)` | `(行範囲, 列範囲, 加算値)` を渡す |
| `a.区間外の最大値()` | `a.maximumOutsideRange()` | 範囲を渡すと外側の最大値を返す関数を作る |

## 二分探索

[Search.swift](../../Sources/CheatCoder/Search/Search.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.下限境界(x)` | `a.bisectLeft(x)` | 昇順で最初にx以上になる位置 |
| `a.上限境界(x)` | `a.bisectRight(x)` | 昇順で最初にxを超える位置 |
| `a.答えで二分探索(where: ok)` | `a.partitioningIndex(where: ok)` | 偽から真に切り替わる最初の位置 |

## 列の動的計画法

[SequenceDP.swift](../../Sources/CheatCoder/DP/SequenceDP.swift) · [OneEdit.swift](../../Sources/CheatCoder/String/OneEdit.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.最長増加部分列長()` | `a.lisLength()` | 狭義単調増加のLIS長 |
| `a.最長共通部分列の長さ(b)` | `a.lcsLength(b)` | 順序を保って両方から選べる最大の長さ |
| `a.編集距離(to: b)` | `a.editDistance(to: b)` | 挿入・削除・置換を各1回と数える |
| `a.編集距離1以下(to: b)` | `a.isWithinOneEdit(of: b)` | 挿入・削除・置換の1回以内で一致するかを線形時間で調べる |

## ゲーム

[Grundy.swift](../../Sources/CheatCoder/GameTheory/Grundy.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.最小除外数()` | `a.mex()` | 含まれない最小の非負整数 |
| `グランディ数(upTo: n, next)` | `grundy(upTo: n, next)` | 各状態から移れる、番号の小さい状態を返す関数を渡す |

## 整数と集計

[Arithmetic.swift](../../Sources/CheatCoder/Math/Arithmetic.swift) · [包除原理](../../Sources/CheatCoder/Math/InclusionExclusion.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.包除原理(intersectionSize)` | `a.inclusionExclusion(intersectionSize)` | 共通部分の個数から和集合の個数を求める |
| `a.総和()` | `a.reduce(0, +)` | 空なら0 |
| `a.総積()` | `a.reduce(1, *)` | 空なら1 |
| `n.切り上げ除算(d)` | `n.ceil(d)` | 商を正の無限大側に丸める |
| `n.切り捨て除算(d)` | `n.floor(d)` | 商を負の無限大側に丸める |
| `n.非負の剰余(d)` | `n.mod(d)` | 例えば `(-7).mod(3) == 2` |
| `最大公約数(a, b)` | `gcd(a, b)` | 2数のGCD |
| `最小公倍数(a, b)` | `lcm(a, b)` | 2数のLCM |
| `繰り返し二乗法(x, n, m)` | `pow_mod(x, n, m)` | xのn乗をmで割った余り |
| `n.約数列挙()` | `n.divisors()` | 約数を昇順で返す |
| `約数個数表(upTo: n)` | `divisorCounts(upTo: n)` | 1〜nの正の約数の個数。添字0は0 |
| `n.平方因子除去()` | `n.squareFreePart()` | 正整数から最大の平方因子を除く |
| `n.平方数判定` | `n.isPerfectSquare` | 0を含む平方数の判定 |
| `n.素因数分解()` | `n.primeFactors()` | 素因数と指数の組 |
| `n.素数判定` | `n.isPrime` | [素数かを判定する](../../Sources/AtCoderAdditionals/Primes.swift)。1以下は false |
| `素数列挙(upTo: n)` | `primes(upTo: n)` | n以下の素数を列挙する |
| `n.整数平方根()` | `n.integerSquareRoot()` | 平方根の整数部分 |
| `n.桁和()` | `n.digitSum()` | 十進表記の各桁の和 |
| `n.二進数の桁列()` | `n.binaryDigits()` | 上位桁から並べる |
| `n.十進数の桁列()` | `n.decimalDigits()` | 上位桁から並べる |
| `[Int](n, 基数: b, 最小桁数: w)` | `[Int](n, radix: b, minimumWidth: w)` | 各桁の数値 |
| `[Character](n, 基数: b, 最小桁数: w)` | `[Character](n, radix: b, minimumWidth: w)` | 各桁の文字 |
| `[UInt8](n, 基数: b, 最小桁数: w)` | `[UInt8](n, radix: b, minimumWidth: w)` | 各桁のASCIIコード |
| `String(n, 基数: b, 最小桁数: w)` | `String(n, radix: b, minimumWidth: w)` | 先頭を0で埋めた文字列 |
| `Int(桁列: a, 基数: b)` | `Int(digits: a, radix: b)` | 上位桁から整数に戻す。下位桁が先なら `a.reversed()` を渡す |
| `n.二で割れるだけ割る()` | `n.oddPart()` | 2の因子を取り除く |

## 数学と整数演算

[整数区間](../../Sources/CheatCoder/Math/IntegerIntervals.swift)・[等差数列](../../Sources/CheatCoder/Math/ArithmeticProgression.swift)・[組合せと階乗](../../Sources/CheatCoder/Math/Combinatorics.swift)・[整数根](../../Sources/CheatCoder/Math/Arithmetic.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `(l...r).倍数の個数(d)` | `(l...r).countMultiples(of: d)` | 正の d の倍数を数える。区間内の 0 も含む |
| `(l...r).合同な整数の個数(a, 法: d)` | `(l...r).countCongruent(to: a, modulo: d)` | a + kd が閉区間に入る整数 k を数える。d は正 |
| `(l...r).平方数の個数()` | `(l...r).countPerfectSquares()` | 平方数を列挙せずに数える。0 も平方数 |
| `n.整数立方根()` | `n.integerCubeRoot()` | 非負の n に対して x³ ≤ n となる最大の整数 x |
| `等差数列の和(初項: a, 公差: d, 項数: n)` | `arithmeticSum(first: a, difference: d, count: n)` | 公差は負でもよい。空の和は 0 |
| `n.組合せ数(k)` | `n.choose(k)` | n は非負。k が 0...n の外なら 0。法付きの二項係数は次節を参照 |
| `n.階乗の素因数指数(p)` | `n.factorialExponent(ofPrime: p)` | n! に含まれる素数 p の指数。素数判定は呼び出し側で済ませる |

### 問題での使い分け

- ABC334B で基準点 a から間隔 m で並ぶ木は `(l...r).countCongruent(to: a, modulo: m)` 本。負の座標でも同じ式を使える。
- ABC428D では連結する数の桁数を固定し、連結後の各区間に `countPerfectSquares()` を使う。連結時点で Int を超える場合は、掛け算の前に Int128 に変換する。
- ABC397D では差の候補を `1...n.integerCubeRoot()` に絞れる。各候補が方程式を満たすかは別に判定する。
- ABC442C では著者を除いた候補者から利害関係者を引き、`(n - 1 - degree).choose(3)` で査読者の組数を求める。
- ABC280D では K の素因数ごとに `n.factorialExponent(ofPrime: p) >= exponent` を確認し、全てを満たす最小の n を二分探索する。

ABC253D で 1 から n までの d の倍数の和を求める場合、項数を求めてから等差数列の和を使える。n と d は正とする。

```swift
let count = (1...n).countMultiples(of: d)
let sum = arithmeticSum(first: d, difference: d, count: count)
```

この例では項数を `n / d` と書いてもよい。下限が 1 以外の場合にも同じ数え方を使えるが、初項は区間内の最初の倍数に合わせる。

## 実験先への案内（外部には非公開）

[Experimental.swift](../../Sources/CheatCoder/Math/Experimental.swift) の次の名前は、補完から実装先を見つけるための目印です。呼び出すと `fatalError` で停止します。

| 補完名 | 実装先 |
|---|---|
| `二項係数()` | [Binomial.swift](../AtCoderLecturesTests/Counting/Candidates/Binomial.swift) |

## 検討中

次の3件は `#if false` で無効にしています。

- [グループごとの最小最大値](../../Sources/CheatCoder/Collections/CollectionOperations.swift)
- [しゃくとり法](../../Sources/CheatCoder/RangeQuery/PrefixReductions.swift)
- [二次元累積最大値](../../Sources/CheatCoder/RangeQuery/PrefixReductions.swift)
