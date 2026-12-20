# flatReduce と flatReductions で深さ優先探索を書く

深さ優先探索（DFS）で「次にどこへ進めるか」をクロージャに書く。次の候補を順に返すと、最初の候補の先を探索し終えてから、二つ目の候補へ進む。行き止まりでは空の列を返す。

どちらのメソッドを使うかは、**どの時点で答えを受け取りたいか**で決まる。

| 受け取りたいもの | 書き方 |
|---|---|
| ちょうど K 歩進んだ状態 | `(0..<k).flatReduce(start, step)` |
| 0 歩から K 歩までに訪れる全状態 | `(0..<k).flatReductions(start, step)` |
| 歩数にかかわらず、ゴールに着いた状態 | `(0..<k).flatReductions(start, step).lazy.filter(isGoal)` |
| 枝ごとに行き止まりまで進む | `(0...).flatReductions(start, step)` |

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
print(Array(steps.flatReduce(1, children)))      // [4, 5]
print(Array(steps.flatReductions(1, children)))  // [1, 2, 4, 5, 3]
```

**3 も葉なのに、最初の結果には入らない。** [flatReduce](../Sources/AlgorithmsExtra/FlatReduce.swift) は入力を最後まで使った状態を返す。3 からは次に進めず、あと 1 歩を消費できない。

[flatReductions](../Sources/AlgorithmsExtra/FlatReductions.swift) は、子を調べる前に現在の状態を返す。再帰で書くと、次の `print` と同じ順になる。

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

let paths = (0..<(edges.count - 1)).flatReductions(start, step)
let costs = paths.lazy.filter { $0.vertex == goal }.map(\.xor)
print(costs.min()!)  // 1
```

頂点が N 個なら最大 N − 1 歩で足りる。終点で `[]` を返すと、その先へ進まずに次の枝へ移る。終点自体はすでに返っているので、1 歩で着いた経路の 1 と、2 歩で着いた経路の 3 XOR 5 = 6 を両方比較できる。

`visited` は経路ごとに持つ。別の経路で同じ頂点に着いても、そこまでの XOR が違うことがある。全経路で訪問済みの印を共有すると、その候補を失う。

## 途中の状態をそのまま答えにする

[ABC321 C](https://atcoder.jp/contests/abc321/tasks/abc321_c) では、左から右へ桁が狭義単調減少する正の整数を考える。たとえば 32 の右には 0 か 1 を足せる。32 自身も答えの候補になる。

```swift
let numbers = (1...9).flatMap { first in
  (0..<9).flatReductions(first) { n, _ in
    (0..<(n % 10)).map { n * 10 + $0 }
  }
}.sorted()
print(numbers.count)  // 1022
```

先頭の 1 桁を選んだ後は、最大 9 桁追加できる。末尾が 0 になると `0..<0` が空になり、その枝が終わる。DFS の訪問順は数の大小順と異なるので、最後に整列して K 番目を `numbers[k - 1]` で読む。

## 深さの上限を省略する

ABC321 C では末尾の数字が必ず小さくなるので、先ほどの `(0..<9)` を `(0...)` に替えても同じ結果になる。最初の木でも、次のように書けば各枝の終わりを `children` だけで決められる。

```swift
print(Array((0...).flatReductions(1, children)))  // [1, 2, 4, 5, 3]
```

`(0...)` では根の深さを 0 として、子へ進むたびに 1 を足す。`(1...)` なら根から 1 で数える。内部では `Int.max` に達した状態まで返し、その子は調べない。最初の枝が延々と続けば次の枝に進めない。循環のあるグラフでは、再訪を防ぐか、歩数の上限を決めておく。

## 探索をいつ止めるか

- `step` で `[]` を返すと、その枝だけが終わる。
- `filter` は受け取る状態を絞る。条件に合わない状態の子も探索する。
- `first(where:)` は最初の一致で探索全体を止める。最初に見つかる経路が最短とは限らない。

どちらのメソッドも結果を一つずつ生成する。例の `Array(...)` は順序を表示するために全件を取り出している。途中で止めたいときは、列に直接 `first(where:)` を使う。探索中は深さごとに残りの候補を保持する。候補を配列で返す場合は、その配列の分もメモリを使う。
