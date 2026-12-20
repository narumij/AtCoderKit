# 合流する経路を数える — flatReductions とメモ化

次のグラフで 0 から 3 へ進む経路は何通りあるか。

```text
     0
    / \
   1   2
    \ /
     3
```

答えは 2 通り。頂点 3 を訪問済みとして二度目の到着を数えずに済ませると、1 通りを見落とす。そこで **3 から先の答えを一度だけ計算し、1 と 2 の両方で使う**。

[試作コード](../Tests/ExperimentalTests/MemoizedDFS.swift) は ExperimentalTests に置いている。以下の例を試すには、このファイルを一緒にコンパイルする。AtCoderKit の公開 API には含まれない。

## 再帰で書くとどうなるか

```swift
let edges = [[1, 2], [3], [3], []]

func countPaths(_ v: Int, memo: inout [Int: Int]) -> Int {
  if let value = memo[v] { return value }
  var result = v == 3 ? 1 : 0
  for child in edges[v] {
    result += countPaths(child, memo: &memo)
  }
  memo[v] = result
  return result
}

var memo: [Int: Int] = [:]
print(countPaths(0, memo: &memo))  // 2
```

頂点 3 から 3 へは、何もせずに到着できる 1 通りがある。そこから戻るときに答えを保存する。2 から 3 に来たときには保存済みの 1 を返す。

## 再帰呼び出しを使わずに書く

```swift
let result: Int = try memoizedDFS(0) { v in
  edges[v]
} combine: { v, counts in
  v == 3 ? 1 : counts.reduce(0, +)
}
print(result)  // 2
```

最初のクロージャで次の状態を列挙する。`combine` には、現在の状態と、列挙した順に並ぶ子の計算結果が渡る。

| 計算を終えた頂点 | 子の計算結果 | 保存する値 |
|---|---|---|
| 3 | `[]` | 1 |
| 1 | `[1]` | 1 |
| 2 | `[1]` | 1 |
| 0 | `[1, 1]` | 2 |

[DFS の帰りがけ処理](AlgorithmsExtra+DFS.md) を使い、`(0...).flatReductions` に「入る」と「出る」を順に返させる。

- 入るとき、計算済みならその枝の展開を省く。未計算なら子の列の末尾に、自分から出るイベントを加える。
- 出るとき、保存しておいた子の一覧から、それぞれの計算結果を引いて `combine` に渡す。

ここで子の一覧を集合に変換すると、同じ子に至る二つの選択を区別できない。たとえば子が `[b, a, b]` なら、b の計算は一度で済むが、b の結果は先頭と末尾の両方に必要になる。

## ABC041 D — 着順をどこまで覚えるか

[徒競走](https://atcoder.jp/contests/abc041/tasks/abc041_d) では、指定された先着条件を満たす着順を数える。1 着と 2 着が A、B でも B、A でも、そこまでの条件を満たしていれば、残りの選手が次に来られる条件は同じになる。そこで、既にゴールした選手の集合を整数のビットで表し、これをメモのキーにする。

`prerequisites[i]` は選手 i より先にゴールすべき選手の集合を表す。選手番号は 0 始まりとする。

```swift
func countOrders(_ prerequisites: [Int]) throws -> Int {
  let goal = (1 << prerequisites.count) - 1
  return try memoizedDFS(0) { mask in
    prerequisites.indices.compactMap { i in
      let bit = 1 << i
      let required = prerequisites[i]
      guard mask & bit == 0, mask & required == required else { return nil }
      return mask | bit
    }
  } combine: { mask, counts in
    mask == goal ? 1 : counts.reduce(0, +)
  }
}

// 選手 0 が選手 2 より先にゴールする。
print(try countOrders([0, 0, 1]))  // 3
```

全員がゴールしたら 1 通り。まだ選手が残っているのに誰も選べないときは、空の配列を足し合わせて 0 通りになる。どちらも子を持たないので、現在の状態を見て区別する。

先着条件がなければ、16 人の着順は 16! 通りあっても、ゴール済みの集合は 2¹⁶ = 65,536 種類しかない。各集合で 16 人を調べれば済む。一般に N 人なら辞書操作を平均定数時間として O(N × 2ᴺ) 時間を使う。

## どこまで使えるか

- 同じキーから先の答えが同じになる必要がある。たとえば移動先が現在地にも依存するなら、訪問済み集合だけでは足りない。
- 計算中の状態に戻ると `MemoizedDFSError.cycle` を投げる。先着条件に矛盾があっても、上のコードでは一歩ごとに選手が増えるため、状態の遷移は循環しない。
- 子をすべて計算してから親を計算する。一つでも解を見つけたら止めたい探索では、直接 `flatReductions` と `first(where:)` を組み合わせるほうが向いている。
- メモは呼び出しごとに作る。到達する状態数を V、子の重複を含めた遷移数を E とすると、状態と結果が固定サイズの場合、メモに O(V)、探索中の子の一覧とイベントに最大 O(V + E) の領域を使う。

[検証コード](../Tests/ExperimentalTests/MemoizedDFSTests.swift) では、4 人の異なる 2 人の間に指定できる先着条件 12 個について、全 4,096 通りを調べた。各条件で 24 通りの順列を直接調べた結果と一致した。

## 再帰版との速度差

**着順の数え上げでは、訪れる状態の数で実装を選べる。** 16 人の全 65,536 状態に到達する例では配列 DP が、17 状態だけに到達する例では再帰メモ化版が最も速かった。試作の `memoizedDFS` は深い経路で再帰呼び出しを避けたい場合に検討できる。

16 人の着順に制約がない場合、 `memoizedDFS` は 82.76 ms、再帰メモ化版は 32.45 ms、配列 DP は 2.74 ms だった。

一方、全員の着順が決まっていて 17 状態しか訪れない場合は、`memoizedDFS` が 9.27 µs、配列 DP が 35.2 µs、再帰メモ化版が 2.09 µs だった。[性能メモ](Performance.md) に入力条件と計測方法をまとめた。メモリ使用量の比較と swift-ac-memoize との統合は行っていない。
