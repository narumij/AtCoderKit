# SwiftGraph

問題の入力を見て、手元の配列に合うファイルを選びます。たとえば「各部屋から次に行く部屋」が一つずつ与えられたら、行き先の配列のまま閉路を調べられます。

```swift
let next = [1, 2, 1, 2]
print(next.cycleVertices().count)  // 2
```

## 入力から選ぶ

パッケージでは `import SwiftGraph` で両方を使えます。提出コードに貼る場合は、必要な操作を含むファイルを選びます。無印は Swift 標準ライブラリだけで動きます。

| 手元のデータ | ファイル | できること |
|---|---|---|
| 各頂点の隣接先 `[[Int]]` | [AdjacencyList.swift](AdjacencyList.swift) | BFS、DFS、二部判定、トポロジカル順 |
| 辺の列 `[(Int, Int)]` など | [EdgeList.swift](EdgeList.swift) | 隣接リストの作成、橋・関節点、Bellman–Ford 法 |
| 状態と次の状態を返す関数 | [StateGraph.swift](StateGraph.swift) | 到達した状態だけを展開する BFS、0-1 BFS |
| 行き先と重み `[[(Int, Weight)]]` | [WeightedAdjacencyList.swift](WeightedAdjacencyList.swift) | ダイクストラ法、相対値の伝播、歩道の列挙 |
| 各頂点の唯一の行き先 `[Int]` | [SuccessorArray.swift](SuccessorArray.swift) | 閉路、周期、K 歩先 |
| 文字盤面 `[[Character]]` | [Grid.swift](Grid.swift) | 四近傍の最短距離、四近傍・八近傍の連結成分 |
| 辺の重みの表 `[[Weight]]` | [AdjacencyMatrix.swift](AdjacencyMatrix.swift) | 全点対最短距離、辺追加後の更新 |
| 各頂点の親 `[Int?]` | [ParentArray.swift](ParentArray.swift) | 根までの経路、深さ、K 代祖先、最小共通祖先 |

### 最短経路の復元と途中経過

非負の重み付き隣接リストで距離だけが必要なら `g.distances(from: 0)` を使います。経路も必要なら、探索結果を保存すると複数の終点に使えます。

```swift
let g: [[(Int, Int)]] = [[(1, 4), (2, 1)], [], [(1, 2)]]
let search = g.shortestPaths(from: 0)
let distance = search.distances[1]  // 3
let path = search.path(to: 1)       // [0, 2, 1]
```

到達できない頂点では距離も経路も `nil` です。

隣接行列の `allPairsDistanceStages(infinity:)` は初期状態と、経由できる頂点を一つずつ増やした各段階の距離行列を順に返します。初期状態を除いて各段階を処理するには `allPairsDistances(infinity:afterEach:)` も使えます。

### ACL を使う場合

次のファイルはそれぞれ単独で貼れます。提出先で Swift 版 AtCoder Library（`import AtCoder`）が必要です。

| ファイル | できること |
|---|---|
| [AdjacencyList+ACL.swift](AdjacencyList+ACL.swift) | 強連結成分の列挙、SCCGraph・DSU への変換 |
| [EdgeList+ACL.swift](EdgeList+ACL.swift) | 連結成分、無向閉路判定、最小全域木、DSU・SCCGraph・最大流・最小費用流への変換 |
| [SuccessorArray+ACL.swift](SuccessorArray+ACL.swift) | 後続配列から SCCGraph を作る、強連結成分から閉路と到達可能な頂点数を求める |

ABC489 D のように閉路上の頂点を数えるなら、冒頭の例と `SuccessorArray.swift` だけで済みます。無印では入次数が 0 の頂点を順に取り除くため、再帰対策は不要です。

| 後続配列の操作 | 無印 | +ACL |
|---|---|---|
| 閉路上の頂点 | `cycleVertices()` | `cycleVerticesUsingSCC()` |
| 各閉路の頂点列 | `cycles()` | `cyclesUsingSCC()` |
| 各頂点から到達可能な頂点数 | `reachableCounts()` | `reachableCountsUsingSCC()` |

### 入力の注意点

頂点番号、行、列は 0 始まりです。入力が 1 始まりなら読み取り時に 1 を引きます。根の親は `nil` です。`[[Int]]` は隣接行列にも使えるため注意してください。`distances(from:)` は各行の整数を行き先の頂点番号として読みます。

## ABC での出現率

ABC001〜488 のうち、問題一覧に含まれなかった ABC316 を除く 487 大会を調べました。公式解説からグラフを使う問題を抽出した調査に基づきます。抽出漏れがあるため、以下は目安です。

- 全 3,054 問のうち、グラフ問題は **472 問（15.5%）** でした。
- グラフ問題が 1 問以上あったのは **301 大会（61.8%）** でした。
- 472 問の内訳は、一般 246 問、木 108 問、グリッド 54 問、状態グラフ 25 問、関数グラフ 21 問、DAG 17 問、なもりグラフ 1 問です。各問を一つに分類しました。

### どの表現をよく使うか

SwiftGraph を解法の主要な処理に使える 327 問について、調査表の「操作候補」の先頭に挙げた表現（無印と `+ACL` の合算）を 1 問につき一つ数えました。**隣接リストと辺リストで 204 問（62.4%）** を占めます。実際の提出コードの利用統計ではありません。

| 表現 | 問題数 | 割合 |
|---|---:|---:|
| AdjacencyList | 115 | 35.2% |
| EdgeList | 89 | 27.2% |
| StateGraph | 36 | 11.0% |
| WeightedAdjacencyList | 33 | 10.1% |
| SuccessorArray | 15 | 4.6% |
| Grid | 13 | 4.0% |
| AdjacencyMatrix | 13 | 4.0% |
| ParentArray | 13 | 4.0% |

### 機能別の出現率

主要な処理に使える 327 問のうち、各機能が操作候補に挙がった問題の割合です。例えば、隣接リスト・状態グラフ・盤面の単位コストの最短距離は、多始点版も含めて同じ行にまとめました。重み付きの最短距離は別に数えています。

複数の機能を組み合わせる問題は、それぞれの行で 1 問と数えます。同じ機能は 1 問につき 1 回だけ数えます。表現別の表と違い、割合の合計は 100% を超えます。二部マッチング用の最大流は「二部マッチング」にだけ含めました。

| 機能 | 主な操作 | 問題数 | 割合 |
|---|---|---:|---:|
| 幅優先探索での最短距離 | `distances` | 65 | 19.9% |
| DFSの訪問順・部分木区間 | `depthFirstOrder` | 38 | 11.6% |
| ダイクストラ法・最早到着時刻 | `distances` | 27 | 8.3% |
| 連結性の管理 | `dsu` | 21 | 6.4% |
| 最大流 | `mfGraph` | 19 | 5.8% |
| 連結成分の列挙 | `connectedComponents` | 18 | 5.5% |
| 全点対最短距離 | `allPairsDistances` | 12 | 3.7% |
| 幅優先探索の親 | `breadthFirstParents` | 12 | 3.7% |
| トポロジカル順 | `topologicalOrder`、`lexicographicallyFirstTopologicalOrder` | 11 | 3.4% |
| 祖先・木上の距離 | `ancestorQueries` | 10 | 3.1% |
| 最小費用流 | `mcfGraph` | 9 | 2.8% |
| 0-1 BFS | `zeroOneDistances` | 9 | 2.8% |
| DFSの入退場 | `depthFirstTraversal` | 9 | 2.8% |
| 関数グラフの閉路 | `cycles`、`cycleVertices` | 9 | 2.8% |
| 二部マッチング | `mfGraph(leftCount:rightCount:)` | 8 | 2.4% |
| 最小全域木 | `minimumSpanningTree` | 7 | 2.1% |
| 辺に沿った値の伝播 | `propagatedValues` | 6 | 1.8% |
| 強連結成分分解 | `sccGraph` | 6 | 1.8% |
| 単純路の列挙 | `forEachSimplePath` | 5 | 1.5% |
| 隣接リストの構築 | `adjacencyList` | 5 | 1.5% |
| 関数グラフの周期 | `orbit` | 4 | 1.2% |
| 負辺を含む最短距離 | `bellmanFord` | 4 | 1.2% |
| 根までの経路 | `pathToRoot` | 4 | 1.2% |
| 二部判定・彩色 | `bipartitions` | 4 | 1.2% |
| 橋・関節点 | `lowlink` | 3 | 0.9% |
| 最短経路数 | `shortestPathCounts` | 2 | 0.6% |
| 根付き木の子 | `children` | 2 | 0.6% |
| 隣接頂点の値の合計 | `neighborSums` | 2 | 0.6% |
| 幅優先順 | `breadthFirstOrder` | 2 | 0.6% |
| ラベル別の最短候補 | `nearestLabels` | 2 | 0.6% |
| 根からの深さ | `depths` | 1 | 0.3% |
| ゲームの後退解析 | `winningStates` | 1 | 0.3% |
| 無向グラフの閉路判定 | `hasUndirectedCycle` | 1 | 0.3% |
| 頂点除去 | `removalOrder` | 1 | 0.3% |
| 全頂点からの距離和 | `distanceSums` | 1 | 0.3% |
| 関数グラフの到達可能頂点数 | `reachableCounts` | 1 | 0.3% |
| 辺追加後の全点対距離更新 | `addEdgeToDistances` | 1 | 0.3% |
| 到達済み集合の更新 | `markReachable` | 1 | 0.3% |
| 歩道の列挙 | `forEachWalk` | 1 | 0.3% |
| 奇閉路の復元 | `oddCycle` | 1 | 0.3% |
| 全頂点のK歩先 | `successors` | 1 | 0.3% |

### C・D・E 問題別の上位5位

SwiftGraph を主要な処理に使える問題を難易度別に集計しました。5 位に同数の機能がある場合はすべて掲載しています。

#### C 問題（28 問）

| 順位 | 機能 | 問題数 | 出現率 |
|---:|---|---:|---:|
| 1 | 幅優先探索での最短距離 | 10 | 35.7% |
| 2 | 連結成分の列挙 | 7 | 25.0% |
| 3 | 単純路の列挙 | 2 | 7.1% |
| 3 | 隣接リストの構築 | 2 | 7.1% |
| 5 | ダイクストラ法・最早到着時刻 | 1 | 3.6% |
| 5 | 最短経路数 | 1 | 3.6% |
| 5 | 全点対最短距離 | 1 | 3.6% |
| 5 | 根付き木の子 | 1 | 3.6% |
| 5 | 橋・関節点 | 1 | 3.6% |
| 5 | 根までの経路 | 1 | 3.6% |
| 5 | 幅優先探索の親 | 1 | 3.6% |
| 5 | 関数グラフの閉路 | 1 | 3.6% |

#### D 問題（81 問）

| 順位 | 機能 | 問題数 | 出現率 |
|---:|---|---:|---:|
| 1 | 幅優先探索での最短距離 | 25 | 30.9% |
| 2 | 連結性の管理 | 6 | 7.4% |
| 2 | 連結成分の列挙 | 6 | 7.4% |
| 4 | 全点対最短距離 | 5 | 6.2% |
| 4 | ダイクストラ法・最早到着時刻 | 5 | 6.2% |
| 4 | DFSの訪問順・部分木区間 | 5 | 6.2% |

#### E 問題（93 問）

| 順位 | 機能 | 問題数 | 出現率 |
|---:|---|---:|---:|
| 1 | 幅優先探索での最短距離 | 18 | 19.4% |
| 2 | ダイクストラ法・最早到着時刻 | 15 | 16.1% |
| 3 | DFSの訪問順・部分木区間 | 8 | 8.6% |
| 4 | 連結性の管理 | 7 | 7.5% |
| 5 | 関数グラフの閉路 | 5 | 5.4% |

### 問題番号別のカバー率

実装 `b2ce79c` と各問の解法を照合しました。全問の AC や実行時間は確認していません。

- **直接** は主要な操作を呼ぶと、添字変換や集計で答えが出ます。
- **合成** はグラフの構築、他の操作との組み合わせ、問題固有の DP や復元が必要です。
- **素材** は隣接先の取得などに使えますが、解法の中心は自分で書きます。
- **不足** は必要な操作や情報を取り出せません。
- **対象外** は ACL を直接使うか、配列や問題固有の計算だけで処理する方が自然な問題です。

カバー率は（直接 ＋ 合成）÷（抽出数 − 対象外）で計算します。例えば D の 100% は、抽出した 95 問から対象外 14 問を除いた 81 問に対する割合です。

| 問題 | 抽出数 | 直接 | 合成 | 素材 | 不足 | 対象外 | カバー率 |
|---|---:|---:|---:|---:|---:|---:|---:|
| A | 2 | 0 | 0 | 0 | 0 | 2 | — |
| B | 7 | 3 | 1 | 0 | 0 | 3 | 100.0% |
| C | 31 | 13 | 15 | 0 | 0 | 3 | 100.0% |
| D | 95 | 23 | 58 | 0 | 0 | 14 | 100.0% |
| E | 113 | 12 | 81 | 2 | 0 | 18 | 97.9% |
| F | 101 | 1 | 50 | 1 | 18 | 31 | 72.9% |
| G | 92 | 0 | 57 | 4 | 4 | 27 | 87.7% |
| H | 6 | 0 | 4 | 0 | 0 | 2 | 100.0% |
| Ex | 25 | 0 | 9 | 1 | 2 | 13 | 75.0% |
| 全体 | 472 | 52 | 275 | 8 | 24 | 113 | 91.1% |

対象外も含めると、抽出した 472 問のうち 327 問（69.3%）で主要な処理に使えます。問題別の使用例は [SwiftGraphTests](../../Tests/SwiftGraphTests/) にあります。

## 設計方針

- グラフの種類を先に決めなくても使えるように、データの表現ごとに操作をまとめます。各ファイルの冒頭に入力の約束、`// MARK: -` に対象のグラフと操作を書きます。
- 入力から答えまでを一つの関数にまとめず、問題ごとに変わる条件や集計を呼び出し側に残します。例えば木の部分木サイズは DFS の訪問区間の長さから求められます。
- 必要な部分を貼りやすくするため、ファイル間の依存を避けます。ACL の機能は手元の配列から使えるように変換します。

### 例　辺の列から木の部分木サイズを求める

[EdgeList.swift](EdgeList.swift) と [AdjacencyList.swift](AdjacencyList.swift) を組み合わせます。無向辺は一組ずつ渡すと、両方向の隣接先が登録されます。

```swift
let edges = [(0, 1), (0, 2), (1, 3)]
let tree = edges.adjacencyList(vertexCount: 4, directed: false)
let (_, ranges) = tree.depthFirstOrder(from: 0)
print(ranges.map { $0!.count })  // [4, 2, 1, 1]
```

この例では木が連結なので全頂点を訪問します。一般のグラフでは始点から到達できない頂点の区間は `nil` です。

## AtCoder 2025 で SCC の再帰クラッシュを避ける

搭載版の Swift 版 ACL（`release/AtCoder/2025`、`528c893`）の `SCCGraph.scc()` は再帰 DFS を使います。長い鎖や大きな閉路でスタックがあふれる場合は、**スタックサイズを 64 MiB に設定したスレッドで解法を実行します。** ACL や SwiftGraph の実装はそのまま使えます。

入力から出力までを `main()` に入れ、末尾の `main()` の直接呼び出しを下の `let done` 以降に置き換えます。次の例はそのまま実行できます。

```swift
import AtCoder
import Dispatch
import Foundation

func main() {
  // ここを入力・解法・出力に置き換える。
  var graph = SCCGraph(3)
  graph.add_edge(0, 1)
  graph.add_edge(1, 2)
  graph.add_edge(2, 1)
  print(graph.scc().count)  // 2
}

let done = DispatchSemaphore(value: 0)
let worker = Thread {
  main()
  done.signal()
}
worker.stackSize = 64 * 1024 * 1024
worker.start()
done.wait()
```

`worker.start()` の前に `stackSize` を指定します。`main()` が戻ると `done.signal()` で完了が通知されます。元のスレッドは `done.wait()` で待つので、出力前にプログラムが終了するのを防げます。

- 隣接リストや辺リストから作った `SCCGraph` にも同じ方法が使えます。
- 後続配列の `cycleVerticesUsingSCC()`、`cyclesUsingSCC()`、`reachableCountsUsingSCC()` も内部で `scc()` を呼びます。
- 同じ搭載版の `MFGraph.flow` は明示スタックを使うため、最大流だけならこの対策は不要です。
