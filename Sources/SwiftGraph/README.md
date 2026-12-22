# SwiftGraph

問題の入力を見て、手元の配列に合うファイルを選びます。たとえば「各部屋から次に行く部屋」が一つずつ与えられたら、行き先の配列のまま閉路を調べられます。

```swift
let next = [1, 2, 1, 2]
print(next.cycleVertices().count)  // 2
```

## 入力から選ぶ

パッケージで使うときは `import SwiftGraph`。提出先に SwiftGraph がなければ、必要なファイルの中身を提出コードに貼ります。各ファイルは単独で使えます。表の「ACL」が必要なファイルは Swift 版 AtCoder Library の `import AtCoder` を含みます。

| 手元のデータ | ファイル | できること | ACL |
|---|---|---|---|
| 各頂点の隣接先 `[[Int]]` | [AdjacencyList.swift](AdjacencyList.swift) | BFS、DFS、二部判定、トポロジカル順 | 必要 |
| 辺の列 `[(Int, Int)]` など | [EdgeList.swift](EdgeList.swift) | 隣接リストの作成、連結成分、橋、ACL への変換 | 必要 |
| 状態と次の状態を返す関数 | [StateGraph.swift](StateGraph.swift) | 到達した状態だけを展開する BFS、0-1 BFS | — |
| 行き先と重み `[[(Int, Weight)]]` | [WeightedAdjacencyList.swift](WeightedAdjacencyList.swift) | ダイクストラ法、相対値の伝播、歩道の列挙 | — |
| 各頂点の唯一の行き先 `[Int]` | [SuccessorArray.swift](SuccessorArray.swift) | 閉路、周期、K 歩先 | 必要 |
| 文字盤面 `[[Character]]` | [Grid.swift](Grid.swift) | 四近傍の最短距離、四近傍・八近傍の連結成分 | — |
| 辺の重みの表 `[[Weight]]` | [AdjacencyMatrix.swift](AdjacencyMatrix.swift) | 全点対最短距離、辺追加後の更新 | — |
| 各頂点の親 `[Int?]` | [ParentArray.swift](ParentArray.swift) | 根までの経路、深さ、K 代祖先、最小共通祖先 | — |

頂点番号、行、列は 0 始まりです。入力が 1 始まりなら読み取り時に 1 を引きます。根の親は `nil` です。`[[Int]]` は隣接行列にも使えるため注意してください。`distances(from:)` は各行の整数を行き先の頂点番号として読みます。

## AtCoder 2025 で SCC の再帰クラッシュを避ける

**提出用に SwiftGraph のコードを貼るときは、下のブロックも同じファイルのトップレベルに一度だけ貼ります。** `import AtCoder` は残します。提出ファイルで定義した `SCCGraph` が優先されるので、`sccGraph().scc()` などの呼び出しはそのまま使えます。

搭載版の Swift 版 ACL（`release/AtCoder/2025`、`528c893`）では、強連結成分分解の DFS が再帰で実装されています。長い一本道や大きな閉路では呼び出しスタックがあふれることがあります。最大流の `MFGraph.flow` はすでに明示スタックを使っているので、差し替えは不要です。

| 貼るファイル | この対策が必要になる操作 |
|---|---|
| AdjacencyList.swift | `g.sccGraph().scc()` |
| EdgeList.swift | `edges.sccGraph(vertexCount: n).scc()` |
| SuccessorArray.swift | `next.sccGraph().scc()` と、内部で SCC を使う `cycleVertices()`、`cycles()`、`reachableCounts()` |

次の実装は Kosaraju 法の往路と復路をともにループで処理します。時間・補助空間は O(V + E) です。成分は縮約後のトポロジカル順、成分内の頂点は番号順です。互いに到達できない成分の順序は ACL と異なる場合があります。

```swift
public struct SCCGraph {
  private var graph: [[Int]]
  private var reverse: [[Int]]

  public init(_ n: Int = 0) {
    graph = Array(repeating: [], count: n)
    reverse = Array(repeating: [], count: n)
  }

  public mutating func add_edge(_ from: Int, _ to: Int) {
    graph[from].append(to)
    reverse[to].append(from)
  }

  public func scc() -> [[Int]] {
    // 元のグラフで、各頂点の探索を終えた順に記録する。
    var seen = [Bool](repeating: false, count: graph.count)
    var order = [Int]()
    for root in graph.indices where !seen[root] {
      seen[root] = true
      var stack = [(root, 0)]
      while let (v, i) = stack.popLast() {
        if i == graph[v].count {
          order.append(v)
          continue
        }
        stack.append((v, i + 1))
        let u = graph[v][i]
        if !seen[u] {
          seen[u] = true
          stack.append((u, 0))
        }
      }
    }

    // 終了順を逆にたどり、逆辺で到達できる未確定の頂点をまとめる。
    var id = [Int](repeating: -1, count: graph.count)
    var count = 0
    for root in order.reversed() where id[root] == -1 {
      id[root] = count
      var stack = [root]
      while let v = stack.popLast() {
        for u in reverse[v] where id[u] == -1 {
          id[u] = count
          stack.append(u)
        }
      }
      count += 1
    }
    var groups = [[Int]](repeating: [], count: count)
    for v in graph.indices { groups[id[v]].append(v) }
    return groups
  }
}
```

この差し替えが効くのは、提出コード内で修飾なしの `SCCGraph` を使う箇所です。`AtCoder.SCCGraph` と明記した箇所や、コンパイル済みのライブラリ内部の呼び出しには効きません。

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

## ABC での出現率

ABC001〜488 のうち、問題一覧に含まれなかった ABC316 を除く 487 大会を調べました。公式解説からグラフを使う問題を抽出した調査に基づきます。抽出漏れがあるため、以下は目安です。

- 全 3,054 問のうち、グラフ問題は **472 問（15.5%）** でした。
- グラフ問題が 1 問以上あったのは **301 大会（61.8%）** でした。
- 472 問の内訳は、一般 246 問、木 108 問、グリッド 54 問、状態グラフ 25 問、関数グラフ 21 問、DAG 17 問、なもりグラフ 1 問です。各問を一つに分類しました。

### どのファイルをよく使うか

SwiftGraph を解法の主要な処理に使える 327 問について、調査表の「操作候補」の先頭に挙げたファイルを 1 問につき一つ数えました。**隣接リストと辺リストで 204 問（62.4%）** を占めます。実際の提出コードの利用統計ではありません。

| ファイル | 問題数 | 割合 |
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

複数の機能を組み合わせる問題は、それぞれの行で 1 問と数えます。同じ機能は 1 問につき 1 回だけ数えます。ファイル別の表と違い、割合の合計は 100% を超えます。二部マッチング用の最大流は「二部マッチング」にだけ含めました。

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
