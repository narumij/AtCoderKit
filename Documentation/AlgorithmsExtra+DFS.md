# flatReduce と flatExpand で深さ優先探索を書く

以下の探索には `import AlgorithmsExtra` を使う。

`steps.flatExpand(preorder: root, step)` は根から行きがけ順に訪れた全ノードを配列で返す。
`steps.lazy.flatExpand(preorder: root, step)` は同じ順で、要求された分だけ探索する。
`(0...)` で深さを指定せずに全件を受け取る場合は、探索が有限回で終わることを確認する。

行きがけ順は「親を 1 件出し、各子の探索結果を順につなぐ」と書ける。

```swift
import Algorithms

func visit(_ node: Int, _ depth: Int) -> [Int] {
  let here = CollectionOfOne(node)
  guard depth < limit else { return Array(here) }
  let rest = children(node, depth)
    .flatMap { visit($0, depth + 1) }
  return Array(chain(here, rest))
}
```

どちらも Swift Algorithms の `chain` で親と子孫をつなぐ。遅延版では最初の `flatMap` で、子の生成を次の値が必要になるまで遅らせる。

```swift
import Algorithms

func lazyVisit(_ node: Int, _ depth: Int) -> AnySequence<Int> {
  let here = CollectionOfOne(node)
  guard depth < limit else { return AnySequence(here) }
  let rest = here.lazy
    .flatMap { children($0, depth) }
    .flatMap { lazyVisit($0, depth + 1) }
  return AnySequence(chain(here, rest))
}
```

[FlatExpand.swift](../Sources/AlgorithmsExtra/Expand/FlatExpand.swift) の各メソッドの先頭に、探索順を示す再帰合成版を置いた（`#if FLAT_EXPAND_COMPOSITION`）。深い探索では再帰が呼び出しスタックを使い切ることがあるため、通常は `#else` の明示スタック版を使う。どちらも `chain(here, rest)` で根と子孫をつなぐ。

以下はすべて [遅延版](AlgorithmsExtra.md#flat-系の即時評価と遅延評価) を使う。

深さ優先探索（DFS）で「次にどこへ進めるか」をクロージャに書く。次の候補を順に返すと、最初の候補の先を探索し終えてから、二つ目の候補へ進む。行き止まりでは空の列を返す。

**どの状態を、どの単位で受け取りたいか**でメソッドを選ぶ。

| 受け取りたいもの | 書き方 |
|---|---|
| ちょうど K 歩進んだ状態 | `(0..<k).lazy.flatReduce(start, step)` |
| ちょうど K 歩進んだ経路ごとの履歴 | [flatReductions](#経路ごとに履歴を残す) |
| 0 歩から K 歩までに訪れる全状態 | `(0..<k).lazy.flatExpand(preorder: start, step)` |
| K 歩以内にゴールに着いた状態 | `(0..<k).lazy.flatExpand(preorder: start, step).lazy.filter(isGoal)` |
| 枝ごとに行き止まりまで進む | `(0...).lazy.flatExpand(preorder: start, step)` |

**枝ごとに深さが変わる探索には、`(0...).lazy.flatExpand(preorder:_:)` を使える。**

枝ごとに配列を持つ集合分割では、配列を直接更新して戻す再帰版のほうが速かった。[性能メモ](Performance.md) に入力と測定条件を示す。

各例は冒頭に `import AtCoderKit` を書いて使う。

## 同じ木を二通りに読む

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
print(Array(steps.lazy.flatExpand(preorder: 1, children)))  // [1, 2, 4, 5, 3]
```

**3 も葉なのに、最初の結果には入らない。** [flatReduce](../Sources/AlgorithmsExtra/Reduce/FlatReduce.swift) は入力を最後まで使った状態を返す。3 からは次に進めず、あと 1 歩を消費できない。

[flatExpand(preorder:_:)](../Sources/AlgorithmsExtra/Expand/FlatExpand.swift) は、子を調べる前に現在の状態を返す。再帰で書くと、次の `print` と同じ順になる。

```swift
func visit(_ n: Int, _ depth: Int) {
  print(n)
  guard depth < 2 else { return }
  for child in children(n, depth) {
    visit(child, depth + 1)
  }
}
visit(1, 0)
```

クロージャの第 2 引数には入力の要素が渡る。`0..<k` を使うと、これが現在の深さになる。兄弟の 2 と 3 から次に進むときは、どちらにも 1 が渡る。

## 経路ごとに履歴を残す

[flatReductions](../Sources/AlgorithmsExtra/Reductions/FlatReductions.swift) は初期状態から最後まで進めた経路を一つずつ返す。同じ木で、出発点 1 から 2 歩進めた経路を列挙する。

```swift
let paths = steps.lazy.flatReductions(1, children)
print(Array(paths))  // [[1, 2, 4], [1, 2, 5]]
```

頂点 3 では 2 歩目に進めないため、経路 `[1, 3]` は結果に含まれない。頂点 3 自体も訪問順に受け取るには `steps.lazy.flatExpand(preorder: 1, children)` を使う。次の候補を決めるときに経路全体を参照したい場合は [flatSelections](../Sources/AlgorithmsExtra/Selections/FlatSelections.swift) を使う。

各経路の末尾を取ると、`flatReduce` と同じ順で 4 と 5 が得られる。

**訪問順と終点を両方記録しても、経路を復元できない場合がある。** 例えば、根 0 の子は順に 1 と 2 で、片方だけがさらに 2 へ進めるとする。

| さらに進める子 | 訪問順 | 2 歩後の状態 | 2 歩進んだ経路 |
|---|---|---|---|
| 1 | 0, 1, 2, 2 | 2 | 0 → 1 → 2 |
| 2 | 0, 1, 2, 2 | 2 | 0 → 2 → 2 |

### 平行辺を区別する

[最短経路の検算](../Tests/AlgorithmsAdvanceTests/Integration/TransduceIntegrationTests.swift)では、頂点 0 から 1 へ向かう辺が 2 本ある。どちらを通っても頂点列は同じだが、選んだ辺の番号は異なる。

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

`flatReductions` は同じ頂点列を 2 件とも残す。辺番号を復元したいときは、`flatTransduce` で次の頂点を状態に、隣接リスト内の添字を出力にする。[ABC233 C の例](../Tests/AlgorithmsAdvanceTests/Integration/SelectionHistoryTests.swift)でも、残りの商を状態に、選んだ玉の添字を出力にすると、同じ数が書かれた玉を区別できる。

## ゴールに着いた枝だけを止める

[ABC396 D](https://atcoder.jp/contests/abc396/tasks/abc396_d) では、始点から終点まで同じ頂点を二度通らずに進み、通った辺の重みの XOR を最小にする。

次の例には、0 → 2 と 0 → 1 → 2 の二つの経路がある。頂点番号は 0 から始める。

```swift
let edges = [[(2, 1), (1, 3)], [(0, 3), (2, 5)], [(0, 1), (1, 5)]]
let goal = edges.count - 1
typealias Path = (vertex: Int, visited: Int, xor: Int)
let start: Path = (0, 1, 0)

func step(_ path: Path, _ depth: Int) -> [Path] {
  if path.vertex == goal { return [] }
  return edges[path.vertex].compactMap { v, weight in
    let bit = 1 << v
    guard path.visited & bit == 0 else { return nil }
    return (v, path.visited | bit, path.xor ^ weight)
  }
}

let paths = (0..<(edges.count - 1)).lazy.flatExpand(preorder: start, step)
let costs = paths.lazy.filter { $0.vertex == goal }.map(\.xor)
print(costs.min()!)  // 1
```

頂点が N 個なら最大 N − 1 歩で足りる。終点で `[]` を返すと、その先へ進まずに次の枝へ移る。終点自体はすでに返っているので、1 歩で着いた経路の 1 と、2 歩で着いた経路の 3 XOR 5 = 6 を両方比較できる。

`visited` は経路ごとに持つ。別の経路で同じ頂点に着いても、そこまでの XOR が違うことがある。全経路で訪問済みの印を共有すると、その候補を失う。

## 途中の状態をそのまま答えにする

[ABC321 C](https://atcoder.jp/contests/abc321/tasks/abc321_c) では、左から右へ桁が狭義単調減少する正の整数を考える。たとえば 32 の右には 0 か 1 を足せる。32 自身も答えの候補になる。

```swift
let numbers = (1...9).flatMap { first in
  (0..<9).lazy.flatExpand(preorder: first) { n, _ in
    (0..<(n % 10)).map { n * 10 + $0 }
  }
}.sorted()
print(numbers.count)  // 1022
```

先頭の 1 桁を選んだ後は、最大 9 桁追加できる。末尾が 0 になると `0..<0` が空になり、その枝が終わる。DFS の訪問順は数の大小順と異なるので、最後に整列して K 番目を `numbers[k - 1]` で読む。

## 深さの上限を省略する

ABC321 C では末尾の数字が必ず小さくなるので、先ほどの `(0..<9)` を `(0...)` に替えても同じ結果になる。最初の木でも、次のように書けば各枝の終わりを `children` だけで決められる。

```swift
print(Array((0...).lazy.flatExpand(preorder: 1, children)))  // [1, 2, 4, 5, 3]
```

`(0...)` では根の深さを 0 として、子へ進むたびに 1 を足す。`(1...)` なら根から 1 で数える。内部では `Int.max` に達した状態まで返し、その子は調べない。最初の枝が延々と続けば次の枝に進めない。循環のあるグラフでは、再訪を防ぐか、歩数の上限を決めておく。

## 探索をいつ止めるか

- `step` で `[]` を返すと、その枝だけが終わる。
- `filter` は受け取る状態を絞る。条件に合わない状態の子も探索する。
- `first(where:)` は最初の一致で探索全体を止める。最初に見つかる経路が最短とは限らない。

どちらのメソッドも結果を一つずつ生成する。例の `Array(...)` は順序を表示するために全件を取り出している。途中で止めたいときは、列に直接 `first(where:)` を使う。探索中は深さごとに残りの候補を保持する。候補を配列で返す場合は、その配列の分もメモリを使う。

## 子をすべて訪ねた後に処理する

最初の木で、子から親へ戻るたびに処理したいとする。各頂点で子を列挙した後に、自分から出ることを表す `leave` を一つ追加する。深さ優先なので、最後の子の子孫まで訪ね終えてから、この `leave` が返る。

```swift
enum Event {
  case enter(Int)
  case leave(Int)
}

let events = (0...).lazy.flatExpand(preorder: Event.enter(1)) { event, depth -> [Event] in
  guard case .enter(let v) = event else { return [] }
  return children(v, depth).map(Event.enter) + [.leave(v)]
}

for event in events {
  if case .leave(let v) = event { print(v) }
}
// 4, 5, 2, 3, 1 の順に出力
```

[ABC448 D](https://atcoder.jp/contests/abc448/tasks/abc448_d) のように根から現在地までの値の出現回数を調べるなら、`enter` で加算し、`leave` で減算する。2 から出るときに値を戻せば、3 に進むときには 1 の分だけが残る。途中でループを抜けると、残りの `leave` は届かない。外側で使い続ける変数を更新する場合は、どこで復元するかを決めておく。

[ABC315 E](https://atcoder.jp/contests/abc315/tasks/abc315_e) のように複数の親が同じ子を持つ場合は、`enter` を展開するときに初訪問かを調べる。たとえば 0 → 1、0 → 2、1 → 2 があるとき、0 の子をまとめて訪問済みにすると 1 から 2 に進めない。初訪問のときだけ子と `leave` を返せば、重複した `enter` が届いても、帰りがけの処理は 2、1、0 の順に一度ずつ実行できる。

親の番号が子より小さい 1〜8 頂点の木 5,914 通りで入退場順を、小さい番号から大きい番号へ辺を張る 6 頂点の有向グラフ 32,768 通りで頂点 0 からの帰りがけ順を、それぞれ再帰版と照合した。

## 集合分割では最後の状態を受け取る

[ABC310 D](https://atcoder.jp/contests/abc310/tasks/abc310_d) と [ABC390 D](https://atcoder.jp/contests/abc390/tasks/abc390_d) では、次の要素を既存の組に加えるか、新しい組を一つ作る。今の組数が m なら、選べる番号は `0...m`。新しい組には必ず m を割り当てると、組の名前だけが違う分け方を重複して数えずに済む。

全要素の所属が決まってから採点するので、ここでは `flatReduce` を使える。

| 問題 | 各組に持つ値 | 要素を追加するときの処理 |
|---|---|---|
| ABC310 D | 所属する人のビット集合 | 相性の悪い人がいる組を除き、残り人数で指定の組数に届くか調べる |
| ABC390 D | 石の個数の和 | 全組の XOR から変更前の和を XOR で消し、変更後の和を XOR で加える |

未所属の最小番号を含む組から決める再帰版と比較し、前者は 1〜5 人の全 1,099 通りの相性関係で各組数の件数が、後者は長さ 1〜6、各値 1〜3 の 1,092 列で XOR の集合が一致した。

## 探索の書き方と実行時間

[性能メモ](Performance.md) では、同じ子生成関数を使って `(0...).lazy.flatExpand(preorder:_:)` と再帰版の実行時間を比較した。

### 集合分割の `flatReduce` と再帰版

同じ計測環境で ABC390 D 型の 10 要素を試した。組和の配列を子ごとに渡す `flatReduce` は 13.53 ms だった。一つの配列を更新して戻す再帰版は 2.55 ms だった。候補の作り方も異なるので、この差を配列のコピーだけに帰すことはできない。枝ごとの状態が大きい場合は、更新して戻す方法も比較したい。
