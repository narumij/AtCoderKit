# AlgorithmsExtra — 直積で全探索する

複数の列からそれぞれ1個ずつ選び、全ての組を列挙する。何重のループになるかがコードを書く時点で分かるなら `product`、入力を読んで決まるなら `cartesianProduct()` が使いやすい。

| 場面 | 書き方 | ループで受け取る値 |
|---|---|---|
| 行と列を選ぶ | `product(0..<h, 0..<w)` | `(Int, Int)` |
| 行と列と向きを選ぶ | `product(0..<h, 0..<w, directions)` | `(Int, Int, Character)` |
| N 個の範囲から整数を1個ずつ選ぶ | `ranges.cartesianProduct()` | 長さ N の `[Int]` |

候補列を各要素から作る場合は、`xs.lazy.flatCollect { [$0, -$0] }` と書ける。これは `xs.map { [$0, -$0] }.cartesianProduct()` と同じ順で列挙する。候補列は先に作り、組み合わせは必要な分だけ取り出す。

各メソッド名から実装を開ける。Collect は引数なしで変換済みの値を集め、クロージャを渡すと各要素を変換して集める。

| 変換結果 | 集める | 最終状態 | 途中の状態 |
|---|---|---|---|
| Optional。最初の nil で打ち切る | [maybeCollect](../Sources/AlgorithmsExtra/Collect/MaybeCollect.swift) | [maybeReduce](../Sources/AlgorithmsExtra/Reduce/MaybeReduce.swift) | [maybeReductions](../Sources/AlgorithmsExtra/Reductions/MaybeReductions.swift) |
| 候補列。各選択を列挙する | [flatCollect](../Sources/AlgorithmsExtra/Collect/FlatCollect.swift) | [flatReduce](../Sources/AlgorithmsExtra/Reduce/FlatReduce.swift) | [flatReductions](../Sources/AlgorithmsExtra/Reductions/FlatReductions.swift) |
| Result。最初の失敗を返す | [resultCollect](../Sources/AlgorithmsExtra/Collect/ResultCollect.swift) | [resultReduce](../Sources/AlgorithmsExtra/Reduce/ResultReduce.swift) | [resultReductions](../Sources/AlgorithmsExtra/Reductions/ResultReductions.swift) |

`maybeReductions` と `resultReductions` は成功すると初期値を含む履歴を返す。途中で失敗すると履歴を捨て、以降の入力を読まない。`flatReductions` は完走した各経路の履歴を返す。AlgorithmsAdvance の `flatten(tree:_:)` は分岐を含む全状態を[深さ優先の訪問順](AlgorithmsExtra+DFS.md)で返す。

## 状態と出力から操作を選ぶ

| 操作 | 通常 | Optional | 分岐 | Result |
|---|---|---|---|---|
| Reduce | `reduce` | [maybeReduce](../Sources/AlgorithmsExtra/Reduce/MaybeReduce.swift) | [flatReduce](../Sources/AlgorithmsExtra/Reduce/FlatReduce.swift) | [resultReduce](../Sources/AlgorithmsExtra/Reduce/ResultReduce.swift) |
| Reductions | `reductions` | [maybeReductions](../Sources/AlgorithmsExtra/Reductions/MaybeReductions.swift) | [flatReductions](../Sources/AlgorithmsExtra/Reductions/FlatReductions.swift) | [resultReductions](../Sources/AlgorithmsExtra/Reductions/ResultReductions.swift) |
| Transduce | [transduce](../Sources/AlgorithmsExtra/Transduce/Transduce.swift) | [maybeTransduce](../Sources/AlgorithmsExtra/Transduce/MaybeTransduce.swift) | [flatTransduce](../Sources/AlgorithmsExtra/Transduce/FlatTransduce.swift) | [resultTransduce](../Sources/AlgorithmsExtra/Transduce/ResultTransduce.swift) |
| Selections | [selections](../Sources/AlgorithmsExtra/Selections/Selections.swift) | [maybeSelections](../Sources/AlgorithmsExtra/Selections/MaybeSelections.swift) | [flatSelections](../Sources/AlgorithmsExtra/Selections/FlatSelections.swift) | [resultSelections](../Sources/AlgorithmsExtra/Selections/ResultSelections.swift) |

- Reduce は最後の状態を返す。
- Reductions は初期状態からの履歴を返す。分岐版は途中で途切れた枝を除き、同じ履歴が複数あればそのまま残す。
- Transduce は次へ渡す状態と、各段で出力する値を分ける。分岐版では候補ごとに次の状態と出力を組にする。
- Selections はこれまでに出力した列をそのまま次の計算に使う。

通常の `reduce` は Swift 標準、`reductions` は Swift Algorithms が提供する。Optional と Result は最初の失敗で全体を打ち切る。分岐版で候補が空になると、その枝だけが止まる。

`maybeCollect`、`maybeReduce`、`maybeReductions`、`maybeTransduce`、`maybeSelections` は、クロージャが nil を返すと全体の結果を nil にする。エラーを投げるとそのまま呼び出し元に伝える。どちらも次の入力を読まない。

### flat 系の即時評価と遅延評価

通常の呼び出しは結果をすべて配列に入れて返す。先頭だけを調べるときや全件を保存できないときは、**呼び出しの前に `.lazy` を付ける**。戻り値に `.lazy` を付ける時点では配列が完成している。

| 操作 | 即時評価 | 遅延評価 |
|---|---|---|
| 各経路の最終状態 | `xs.flatReduce(s, step)` | `xs.lazy.flatReduce(s, step)` |
| 各経路の状態履歴 | `xs.flatReductions(s, step)` | `xs.lazy.flatReductions(s, step)` |
| 最終状態と出力列 | `xs.flatTransduce(s, step)` | `xs.lazy.flatTransduce(s, step)` |
| 履歴に応じた選択 | `xs.flatSelections(next)` | `xs.lazy.flatSelections(next)` |
| 独立した選択の直積 | `xs.flatCollect(f)` | `xs.lazy.flatCollect(f)` |

入力と探索が有限で、候補が引数だけで決まるとき、両版は重複を含めて同じ順に結果を返す。[比較テスト](../Tests/ExperimentalTests/EagerTransduceTests.swift)では、枝が途中で消える場合と空入力も調べている。

- `flatReduce`、`flatReductions`、`flatTransduce`、`flatSelections` の即時版は同じ深さの枝をまとめて進める。遅延版は一つの枝を深くたどる。クロージャが呼ばれる順番は異なる。
- AlgorithmsAdvance の `xs.lazy.flatten(tree: s, step)` は深さ優先の行きがけ順で、途中で途切れた枝の状態も残す。終わりが決まっていない探索で先頭だけを使うなら `(0...).lazy.flatten(tree:_:)` を使う。
- `flatCollect` は両版とも各入力を先に一度ずつ変換する。遅延版は組み合わせを要求された分だけ作る。

### selections と transduce を reduce で書く

[selections](../Sources/AlgorithmsExtra/Selections/Selections.swift) の即時版・遅延版と [transduce](../Sources/AlgorithmsExtra/Transduce/Transduce.swift) の即時版には、`#if REDUCE_COMPOSITION` に畳み込みの見本を残している。

| 操作 | 畳み込む値 | 即時版で返すもの | 遅延版で一つずつ返すもの |
|---|---|---|---|
| `selections` | それまでの選択列 | 完成した選択列 | 追加した選択値 |
| `transduce` | 累積値とそれまでの出力列 | 最後の累積値と完成した出力列 | 追加した出力値 |

見本では毎回 `+ [value]` で配列を作る。通常のビルドでは `#else` の実装で配列のコピーを減らす。遅延版の `transduce` は過去の出力を次の計算に使わないので、直近の出力だけを保持する。

### selections と flatSelections

`lazy.selections` は [遅延 reduce](../Sources/AlgorithmsExtra/Reduce/Reduce.swift) で選択値を一つずつ返す。
各ステップで確定するのは、選択列の末尾に追加した一つの値。

```swift
let sums = (1...).lazy.selections { (prefix: [Int], x) in
  (prefix.last ?? 0) + x
}
print(Array(sums.prefix(4)))  // [1, 3, 6, 10]
```

`xs.lazy.reduce(initial: 0, +)` は入力を一つ読むたびに加算後の値を返す。初期値は列に含めない。
たとえば入力が `[1, 2, 3]` なら `[1, 3, 6]` となる。ラベルを省いた `xs.lazy.reduce(0, +)` は標準の即時評価で、最後の値 `6` を返す。

**旧版の `selections` で候補を列挙していた箇所は従来の遅延評価を保つために `lazy.flatSelections` に変更する。** 配列を返すクロージャは、旧名のままでもコンパイルが通って別の結果になる場合がある。

```swift
let values = (0..<2).selections { _, _ in [1, 2] }
let rows = (0..<2).lazy.flatSelections { _, _ in [1, 2] }
// values      == [[1, 2], [1, 2]]
// Array(rows) == [[1, 1], [1, 2], [2, 1], [2, 2]]
```

通常版は各段で一つの値を末尾に加える。親が子より先に現れる木では、親番号を添字にして計算済みの深さを引ける。−1 は根を表す。

```swift
let depths = [-1, 0, 0, 1, 3, 2].selections { (prefix: [Int], parent) in
  parent == -1 ? 0 : prefix[parent] + 1
}
// [0, 1, 1, 2, 3, 2]
```

[ABC274 C](https://atcoder.jp/contests/abc274/tasks/abc274_c) では子の番号から分裂の番号を求め、親の深さを参照する。[ABC309 E](https://atcoder.jp/contests/abc309/tasks/abc309_e) では親の保険があと何世代続くかを参照する。どちらも親が先に現れるので、隣接リストや探索用のキューを作らずに済む。[検算例](../Tests/ExperimentalTests/SelectionAndFrontierTests.swift)

`lazy.flatSelections` と `lazy.flatTransduce` は、探索中に出力を一つずつ追加し、枝を戻るときに取り除く。長さ n の一本道なら、候補の生成と取得が定数時間で、途中の配列を保持しない場合、時間は O(n)。`lazy.flatSelections` の候補列が過去の配列を保持すると、配列のコピーに合計 O(n²) 時間かかる場合がある。

親番号が不正なら計算を打ち切る場合は `maybeSelections`、失敗した位置も返す場合は `resultSelections` が使える。

### 次の値を決めるのに、過去のどこまで読むか

[Grundy 数](../Sources/CheatCoder/Grundy.swift)では、石が i 個のときに移れる状態を `next(i)` で列挙する。移動先がすべて i 未満なら、直前までに出力した配列がそのまま DP 表になる。

```swift
let g = (0...6).selections { (g: [Int], i) in
  let moves = [i - 1, i - 2].filter { $0 >= 0 }
  let seen = Set(moves.map { g[$0] })
  return (0...).first { !seen.contains($0) }!
}
// [0, 1, 2, 0, 1, 2, 0]
```

たとえば石が 4 個なら、3 個と 2 個のときの値は 0 と 2。どちらにも現れない最小の非負整数は 1 になる。CheatCoder ではこの計算を `next(i).lazy.map { g[$0] }.mex()` と書ける。移動先の総数を M とすると、各移動先を定数時間で生成できる場合の時間計算量は平均 O(n + 1 + M)。

一方、[全方位木 DP](../Tests/AtCoderLecturesTests/GraphTheory/Candidates/TreeMessages.swift) で各隣接点の左側をまとめるときは、直前の集計値だけで次の値が決まる。`values.reductions(identity, merge)` の添字 j には j 番目の手前までの集計値が入る。右側は後ろから走査し、`merge(values[j], suffix)` の順で更新すると、文字列連結のように左右を交換できない演算でも元の並びを保てる。

## 候補数を足すか、掛けるか

各入力から候補が出るとき、`flatMap` は候補を順に連結し、`flatCollect` は各位置から一つずつ選んで列を作る。各位置の候補数を並べると、出力件数はそれぞれ**和と積**になる。重複した候補も別々に数える。

| 入力 | `flatMap { $0 }` | `Array(入力.lazy.flatCollect())` |
|---|---|---|
| `[[1, 2], [3]]` | `[1, 2, 3]` | `[[1, 3], [2, 3]]` |
| `[[1], [], [3]]` | `[1, 3]` | `[]` |
| `[]`（軸が 0 本） | `[]` | `[[]]` |

Optional も成功なら候補が 1 個、nil なら 0 個と読める。例えば、入力の順番を保って全員分の点数が必要なら、変換できなかった人を飛ばすと添字がずれる。

```swift
let scores = ["80", "欠席", "90"]
scores.compactMap { Int($0) }      // [80, 90]
scores.maybeCollect { Int($0) }  // nil
```

`maybeMap(_:)` は `maybeCollect(_:)` の別名。`maybeCollect` は「欠席」で止まり、"90" を読まない。`scores.map { Int($0) }.maybeCollect()` も結果は nil だが、先に全員分を変換する。`flatCollect` は空の軸があっても、外側の入力を最後まで読む。

[検算例](../Tests/AlgorithmsExtraTests/Collect/CollectLawsTests.swift)では同じ入力から得た結果と、各操作がどこまで入力を読むかを別々に確かめている。

以下の例は冒頭に `import AtCoderKit` を書くと使える。2引数の `product` は Swift Algorithms の実装が優先される。可変長引数の [product](../Sources/AlgorithmsExtra/Enumeration/Product.swift) と [cartesianProduct()](../Sources/AlgorithmsExtra/Enumeration/CartesianProduct.swift) は AlgorithmsExtra が提供する。

## product — 三重ループを1つのループで書く

盤面の全マスについて、上下左右の各方向を試す。行と列には整数、向きには文字を使える。

```swift
let h = 2, w = 3
let directions = Array("UDLR")

for (row, column, direction) in product(0..<h, 0..<w, directions) {
  print(row, column, direction)
}
```

右端の引数が最初に進む。最初の4組は同じマスの `U`、`D`、`L`、`R` で、5組目は隣のマスの `U` になる。次の三重ループと順序も同じになる。

```swift
for row in 0..<h {
  for column in 0..<w {
    for direction in directions {
      print(row, column, direction)
    }
  }
}
```

可変長引数版は各列の要素型を保ったタプルを返す。各列には `Collection` を渡す。各組を作るたびに先頭からの位置を指定して要素を読むため、長い文字列を繰り返し参照する場合は、先に `Array` に変換しておくと添字の移動が定数時間で済む。

## cartesianProduct() — 入力でループの深さが決まる場合

[ABC367 C](https://atcoder.jp/contests/abc367/tasks/abc367_c) では、第 i 項を 1 以上 Rᵢ 以下から選び、総和が K の倍数になる数列を辞書順に出力する。

```swift
let r = [2, 1, 3]
let k = 3
let ranges = r.map { 1...$0 }

for a in ranges.cartesianProduct() where a.reduce(0, +) % k == 0 {
  print(a.map(String.init).joined(separator: " "))
}
```

出力は次のようになる。

```text
1 1 1
2 1 3
```

各範囲を昇順に渡すと、右端の項から先に変わるので辞書順になる。項数が増えても、ループの追加や再帰関数の用意は要らない。

### 全ての位置で同じ候補から選ぶ場合

[ABC404 D](https://atcoder.jp/contests/abc404/tasks/abc404_d) で各動物園の訪問回数を 0、1、2 回から選ぶ部分も、同じ方法で書ける。

```swift
let n = 3
let choices = Array(repeating: 0...2, count: n)
for visits in choices.cartesianProduct() {
  print(visits)
}
```

この例では `[0, 0, 0]` から `[2, 2, 2]` までの27通りを列挙する。

## 列挙する組の数

組の総数は各列の要素数の積になる。どちらの実装も1組ずつ返すので、最初の数組だけを調べるなら `prefix` を使える。

```swift
let axes = Array(repeating: 0...1, count: 100)
for bits in axes.cartesianProduct().prefix(2) {
  print(bits.suffix(3))  // [0, 0, 0]、[0, 0, 1]
}
```

- 空の列が1つでもあれば、選べる組は0個になる。
- `[[Int]]().cartesianProduct()` のように列自体が0個なら、空の配列を1回返す。
- 同じ値が複数の位置にあれば、それぞれを別の候補として扱う。

途中まで選んだ段階で条件を満たせないと分かる問題では、再帰や多重ループを使うと、その先の組をまとめて省ける。

全探索の結果から第 K 解を取り出す方法や、DP で選択経路を復元する方法は [全探索から DP へ](AlgorithmsExtra+Search.md) を参照。

## 直積・組合せ・順列を集計する

| 目的 | 書き方 | 結果 |
|---|---|---|
| 左の要素ごとに右の列を作り直す | `product(1...2, restarting: { 3...4 })` | (1, 3), (1, 4), (2, 3), (2, 4) |
| 各桁の候補から数を作る | `[[1, 2], [3, 4]].productReduce(0) { $0 * 10 + $1 }` | [13, 14, 23, 24] |
| 2 個選んで和を求める | `Array([1, 2, 4].combinationReduce(ofCount: 2, 0, +))` | [3, 5, 6] |
| 異なる位置から 2 桁を選んで数を作る | `Array([1, 2, 3].permutationReduce(ofCount: 2, 0) { $0 * 10 + $1 })` | [12, 13, 21, 23, 31, 32] |
| 同じ数字の並びを一度ずつ使う | `Array([1, 1, 2].uniquePermutationReduce(ofCount: 2, 0) { $0 * 10 + $1 })` | [11, 12, 21] |

右の列を繰り返し走査できるなら `product(left, right)` を使う。一度しか走査できない場合は `restarting:` に毎回新しい列を返す処理を渡す。

集計では、選び方の先頭が同じなら途中の計算結果を再利用する。`productReduce` は最後の段だけを配列で返す。途中の段も必要なら、AlgorithmsAdvance の [`productReductions`](AlgorithmsAdvance.md#直積を一段ずつ集計する) を使う。

`combinationReduce` と `permutationReduce` は要求された分を順に計算する。`permutationReduce` は `ofCount:` を省くと全要素を使う。同じ値でも位置が違えば別の選択として扱う。

`uniquePermutationReduce` は値の初出順に候補を調べ、同じ値の並びを一度だけ集計する。異なる並びの集計結果が同じなら、結果には両方が残る。

途中で同じ状態に合流する場合は [AlgorithmsAdvance](AlgorithmsAdvance.md) も参照。

## transduce — 累積値を更新しながら一つずつ出力する（暫定採用）

十進数の筆算で、下の桁から順に足した結果が 17、9、9 になったとする。次の桁に渡すのは繰り上がりで、各桁に書くのは 10 で割った余りになる。

```swift
let (carry, digits) = [17, 9, 9].transduce(0) { carry, sum in
  let total = sum + carry
  return (total / 10, total % 10)
}
// carry == 1、digits == [7, 0, 0]（下の桁から順に並ぶ）
```

最後の繰り上がりを最上位に置くと 1007 になる。[transduce](../Sources/AlgorithmsExtra/Transduce/Transduce.swift) は各入力につき一つの値を出力し、最後の累積値も返す。戻り値の `.accumulator` で累積値を、`.outputs` で出力列を取り出せる。累積値と出力は異なる型でもよい。

`xs.lazy.transduce(initial, step)` は出力だけを順に返す。最終状態が必要なら即時版を使う。
即時版は `reduce(initial, combine)`、遅延版は `reduce(initial: initial, combine)` で状態を更新する。
遅延版では各ステップで確定した出力をその場で返せるため、過去の出力列を保存しない。

4つの操作では、クロージャが現在の累積値と入力を受け取り、次の累積値と出力を組にして返す。

| 操作 | クロージャの戻り値 |
|---|---|
| `transduce` | `(Accumulator, Output)` |
| `maybeTransduce` | `(Accumulator, Output)?` |
| `resultTransduce` | `Result<(Accumulator, Output), Failure>` |
| `flatTransduce` | `(Accumulator, Output)` を要素とする列 |

`maybeTransduce` で `nil` を返すと処理が止まる。出力が Optional のときに `(next, nil)` を返すと、出力列に `nil` が入り、累積値 `next` から処理が続く。

| 欲しいもの | 操作 |
|---|---|
| 各要素を独立に変換した結果 | `map` |
| 最後の累積値 | `reduce` |
| 初期値を含む累積値の履歴 | `reductions` |
| 最後の累積値と、各段で出力した値の列 | `transduce` |

空入力では初期値と空配列が返る。各段の処理が定数時間なら、入力 n 件の時間計算量は O(n)。

### 累積値と出力の両方を使う例

[ABC362 C](https://atcoder.jp/contests/abc362/tasks/abc362_c) では、各区間から整数を一つずつ選んで合計を 0 にする。すべて下限を選んだ時点で、合計が正なら解はない。あとは 0 までの不足分を順番に配る。

```swift
func solve(_ ranges: [ClosedRange<Int>]) -> [Int]? {
  let deficit = -ranges.reduce(0) { $0 + $1.lowerBound }
  guard deficit >= 0 else { return nil }
  let (left, values) = ranges.transduce(deficit) { left, range in
    let add = min(left, range.upperBound - range.lowerBound)
    return (left - add, range.lowerBound + add)
  }
  return left == 0 ? values : nil
}
```

各区間で増やせる量は 0 から上限と下限の差までのすべての整数を取れる。先に多く配っても、後の区間では増分を 0 にできる。最後の残量が 0 なら出力列がそのまま解になる。時間計算量は O(n)。

| 問題 | 次の入力へ引き継ぐもの | 答えに使うもの | 操作 |
|---|---|---|---|
| [AGC005 A](https://atcoder.jp/contests/agc005/tasks/agc005_a) | 未消去の S と T の個数 | 最後の個数の合計 | `reduce(into:)` |
| [ABC133 D](https://atcoder.jp/contests/abc133/tasks/abc133_d) | 直前の雨量 | 初期値を含む雨量の列 | `reductions` |
| [ABC240 D](https://atcoder.jp/contests/abc240/tasks/abc240_d) | 同じ数が続く区間のスタックと残数 | 各段の残数だけ | `transduce` |
| [ABC362 C](https://atcoder.jp/contests/abc362/tasks/abc362_c) | 配り切れていない量 | 最後の残量と各区間の値 | `transduce` |

ABC240 D の例では、状態を値で受け取ってスタックを更新するたびに配列がコピーされる場合がある。線形時間で処理するには、スタックをクロージャの外に一つ置き、`map` で各段の残数を返す。[問題別の検算](../Tests/ExperimentalTests/StateOutputSurveyTests.swift)

### 途中で失敗が確定する場合

[AGC032 A](https://atcoder.jp/contests/agc032/tasks/agc032_a) では、完成した配列から挿入手順を逆にたどる。位置と値が一致する要素を右から一つずつ取り除き、取り除いた値を記録する。途中で該当する要素がなくなれば、それまでの記録も使えない。

```swift
func restore(_ target: [Int]) -> [Int]? {
  let undo = target.indices.maybeTransduce(target) { a, _ -> ([Int], Int)? in
    guard let i = a.indices.last(where: { a[$0] == $0 + 1 }) else { return nil }
    var next = a
    let value = next.remove(at: i)
    return (next, value)
  }
  return undo.map { Array($0.outputs.reversed()) }
}
```

例えば [1, 2] で 1 を先に消すと、2 が先頭に移って消せなくなる。位置と値が一致する要素は、その左を一度でも消すと位置が値より小さくなり、二度と一致しない。したがって、最後まで消せる手順では、最初の一手に右端の一致を選ぶ必要がある。残った配列でも同じ判断を繰り返す。時間計算量は O(n²)。

| 問題 | 打ち切る条件 | 操作 |
|---|---|---|
| [ABC265 B](https://atcoder.jp/contests/abc265/tasks/abc265_b) | 到着時のボーナスを足す前に残り時間が 0 以下になる | `maybeReduce` |
| [ABC400 B](https://atcoder.jp/contests/abc400/tasks/abc400_b) | 部分和が上限を超える。後続の項はすべて正 | `maybeReduce` |
| [ABC379 C](https://atcoder.jp/contests/abc379/tasks/abc379_c) | 左側の石が足りない。右の石は左に戻せない | `maybeReduce` |
| [AGC032 A](https://atcoder.jp/contests/agc032/tasks/agc032_a) | 削除できる位置がない。成功時には削除の履歴も必要 | `maybeTransduce` |
| [ARC089 C](https://atcoder.jp/contests/arc089/tasks/arc089_a) | 隣り合う予定の間で距離か偶奇の条件を満たさない | `adjacentPairs().allSatisfy` |

[検算コード](../Tests/ExperimentalTests/FailureSurveyTests.swift)。ABC379 C では最後に総数も確認する。例えば途中で石が余っても、右の空きマスに配れるうちは失敗と判定できない。
