# Educational DP Contest での reduce と reductions の使い分け

## もらう DP と配る DP

[A - Frog 1](#dp-a) では、1 つ先か 2 つ先の足場へ跳べる。

- **[もらう DP](#frog-pull)** では、足場 0 と 1 の費用から **足場 2 の費用を求める**。`reduce` のクロージャは直近 2 つの足場をタプルで返す。
- **[配る DP](#frog-push)** では、足場 2 の費用から **足場 3 と 4 の費用を更新する**。`reduce(into:)` のクロージャは表を `inout` で受け取り、行き先ごとに書き込む。

[B - Frog 2](#dp-b)・[D - Knapsack 1](#dp-d)・[G - Longest Path](#dp-g) でも両方の書き方を試せる。

## DP の状態と累積値

A の **状態** は足場の番号、**状態の値** はそこまでの最小費用。次の呼び出しに引き継ぐタプルや表を **累積値** と呼ぶ。

Swift 標準の `reduce` と `reduce(into:)` は最後の累積値を返す。Swift Algorithms の [`reductions`](https://github.com/apple/swift-algorithms/blob/1.2.1/Guides/Reductions.md) は途中の累積値も返す。

| 欲しい結果 | 書き方 | 例 |
|---|---|---|
| 最後の値 | `reduce` | [F](#dp-f) で長さだけを求めるなら最後の 1 行 |
| 直接更新した表 | `reduce(into:)` | [A](#frog-push) の足場ごとの最小費用 |
| 途中の値を含む配列 | `reductions` | [F](#dp-f) で文字列を復元するための全行 |
| 途中の値を順に使う | `lazy.reductions` | [X](#dp-x) で各ブロックを加える直前の行 |

[EDPC](https://atcoder.jp/contests/dp/tasks?lang=ja) 全 26 問のコードはそれぞれ単独で提出できる。入力には AtCoderKit の `AcFoundation` を使う。

[全問の一覧と計算量](#一覧) ・ [DP の 5 つの定型](#patterns) ・ [動作確認](#動作確認)

<a id="dp-a"></a>

## [A - Frog 1](https://atcoder.jp/contests/dp/tasks/dp_a?lang=ja)

ジャンプごとに高さの差の絶対値を支払い、最後の足場までの総費用を最小にする。以下では高さ `[10, 50, 20, 40, 30]`、足場の番号 0〜4 を例にする。

<a id="frog-pull"></a>

### もらう DP

`Stone` は足場の高さとそこまでの最小費用の組。`via` は、その足場から着地点までのジャンプの費用を加える。

足場 2（高さ 20）に着地するとき、`via(dp.oneBack)` は `40 + 30 = 70`、`via(dp.twoBack)` は `0 + 10 = 10`。最小費用は 10 なので、`reduce` のクロージャは足場 1 と 2 の組 `((50, 40), (20, 10))` を返す。

```swift
// EDPC A - Frog 1（もらう DP）
import AcFoundation

typealias Stone = (height: Int, cost: Int)

func main() {
  let n = Int.stdin
  let h = [Int].stdin(columns: n)
  let first: Stone = (h[0], 0)
  let second: Stone = (h[1], abs(h[1] - h[0]))
  let start = (twoBack: first, oneBack: second)

  let (_, last) = h.dropFirst(2).reduce(start) { dp, height in
    func via(_ from: Stone) -> Int {
      from.cost + abs(height - from.height)
    }

    // 2 つの足場から費用をもらい、安い方を選ぶ
    let cost = min(via(dp.oneBack), via(dp.twoBack))

    return (twoBack: dp.oneBack, oneBack: (height, cost))
  }
  print(last.cost)
}

main()
```

[A の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_a) ・ [一覧](#一覧) ・ [次の解法へ　配る DP](#frog-push)

<a id="frog-push"></a>

### 配る DP

出発点が `from = 2` のとき、`dp[2]` はすでに 10 に確定している。ここから足場 3 へは総費用 30、足場 4 へは総費用 20 で行ける。

`reduce(into:)` のクロージャ 1 回で、`dp[3]` を 50 から 30 に、`dp[4]` を `Int.max` から 20 に書き換える。`dp` を直接更新するので `return dp` は要らない。

```swift
// EDPC A - Frog 1（配る DP）
import AcFoundation

func main() {
  let n = Int.stdin
  let h = [Int].stdin(columns: n)
  let start = [0] + repeatElement(Int.max, count: n - 1)
  let dp = h.indices.dropLast().reduce(into: start) { dp, from in
    for to in (from + 1 ..< n).prefix(2) {
      let cost = dp[from] + abs(h[to] - h[from])

      // 最大 2 つ先まで費用を配り、行き先ごとに安い方を残す
      dp[to] = min(dp[to], cost)
    }
  }
  print(dp.last!)
}

main()
```

[A の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_a) ・ [一覧](#一覧) ・ [次へ　B - Frog 2](#dp-b)

<a id="dp-b"></a>

## [B - Frog 2](https://atcoder.jp/contests/dp/tasks/dp_b?lang=ja)

[A](#dp-a) で 2 つ先までだったジャンプが、K 個先まで届くようになる。

<a id="frog2-pull"></a>

### もらう DP

[A のもらう DP](#frog-pull) と同じ `via` を直近 K 個の足場に適用する。`min(via(dp.oneBack), via(dp.twoBack))` が `prev.lazy.map(via).min()!` になる。

`lazy.map` なら候補の費用を配列にせずに済む。`prev.suffix(k - 1)` に新しい `Stone` を足せば、次に参照する足場だけが残る。

最後の足場の費用は `window.last!.cost`。各足場の費用も欲しければ、`import Algorithms` を加えて `reduce` を `lazy.reductions` に替える。戻り値を `states` とすると、`let costs: [Int] = states.map(\.last!.cost)` で初期値の 0 から順に取り出せる。

```swift
// EDPC B - Frog 2（もらう DP）
import AcFoundation

typealias Stone = (height: Int, cost: Int)

func main() {
  let (n, k): (Int, Int) = stdin()
  let h = [Int].stdin(columns: n)
  let start: [Stone] = [(h[0], 0)]

  let window = h.dropFirst().reduce(start) { prev, height in
    func via(_ from: Stone) -> Int {
      from.cost + abs(height - from.height)
    }

    // 最大 K 個の足場から費用をもらい、最も安いものを選ぶ
    let cost = prev.lazy.map(via).min()!

    return prev.suffix(k - 1) + [(height, cost)]
  }
  print(window.last!.cost)
}

main()
```

[B の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_b) ・ [一覧](#一覧) ・ [次の解法へ　配る DP](#frog2-push)

<a id="frog2-push"></a>

### 配る DP

[A の配る DP](#frog-push) のクロージャで `prefix(2)` を `prefix(k)` に替えるだけでいい。残りの足場が K 個より少なければ、最後の足場まで配る。

```swift
// EDPC B - Frog 2（配る DP）
import AcFoundation

func main() {
  let (n, k): (Int, Int) = stdin()
  let h = [Int].stdin(columns: n)
  let start = [0] + repeatElement(Int.max, count: n - 1)
  let dp = h.indices.dropLast().reduce(into: start) { dp, from in
    for to in (from + 1 ..< n).prefix(k) {
      let cost = dp[from] + abs(h[to] - h[from])

      // 最大 K 個先まで費用を配り、行き先ごとに安い方を残す
      dp[to] = min(dp[to], cost)
    }
  }
  print(dp.last!)
}

main()
```

[B の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_b) ・ [一覧](#一覧) ・ [次へ　C - Vacation](#dp-c)

<a id="dp-c"></a>

## [C - Vacation](https://atcoder.jp/contests/dp/tasks/dp_c?lang=ja)

毎日 A・B・C のどれかを選ぶ。同じ活動を 2 日続けて選べないとき、N 日間の幸福度の合計を最大にしたい。

ある日までの合計が等しくても、最後に選んだ活動によって翌日の選択肢が変わる。そこで `(日数, 最後の活動)` を状態とし、各状態での幸福度の最大値を求める。

今日 A を選ぶなら、昨日選んだのは B か C。`reduce` の累積値 `prev` から `max(prev.b, prev.c)` をもらい、今日の幸福度 `today.a` を足す。初期値は `(a: 0, b: 0, c: 0)` で、初日はどの活動も選べる。

最終日の組を `(a, b, c)` で受け取り、そのうち最も高い値を答える。

```swift
// EDPC C - Vacation
import AcFoundation

func main() {
  let n = Int.stdin
  let days = (0..<n).map { _ in
    (a: Int.stdin, b: Int.stdin, c: Int.stdin)
  }
  let start = (a: 0, b: 0, c: 0)
  let (a, b, c) = days.reduce(start) { prev, today in
    // 今日と違う 2 つの活動から、昨日までの幸福度が高い方をもらう
    (
      a: max(prev.b, prev.c) + today.a,
      b: max(prev.a, prev.c) + today.b,
      c: max(prev.a, prev.b) + today.c
    )
  }
  print(max(a, b, c))
}

main()
```

[C の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_c) ・ [一覧](#一覧) ・ [次へ　D - Knapsack 1](#dp-d)

<a id="dp-d"></a>

## [D - Knapsack 1](https://atcoder.jp/contests/dp/tasks/dp_d?lang=ja)

容量 W のナップサックに入る品物の総価値を最大にする。各品物は 1 個まで。表の j 列目には、これまでの品物を重さの合計が **j 以下** になるように選んだときの最大価値を置く。

<a id="knapsack-pull"></a>

### もらう DP

重さ w、価値 v の品物を取らなければ `prev[j]`、取れる容量（j ≥ w）なら `prev[j - w] + v` も候補になる。`skip` と `take` をどちらも **前の行** から作るので、同じ品物を 2 度使うことがない。

容量 6 で、`(重さ, 価値)` が `(3, 1)`、`(4, 2)` の 2 品を処理したところに `(2, 1)` を加える。

| 容量 | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 取らない `skip` | 0 | 0 | 0 | 1 | **2** | 2 | 2 |
| 取る `take` | — | — | **1** | 1 | 1 | 2 | **3** |
| `zip(skip, take).map(max)` | 0 | 0 | 1 | 1 | 2 | 2 | 3 |

容量 6 の列は、取らなければ容量 6 の列から価値 2、取れば容量 4 の列から価値 `2 + 1 = 3` をもらう。大きい方を選ぶと 3 になる。

品物が入らない先頭 w 列には、`chain` で `Int.min`（表の —）を補う。これで同じ容量の候補が縦にそろい、`zip` は `skip` の末尾で止まる。

```swift
// EDPC D - Knapsack 1（もらう DP）
import AcFoundation
import Algorithms

func main() {
  let (n, capacity): (Int, Int) = stdin()
  let items = (0..<n).map { _ in
    (weight: Int.stdin, value: Int.stdin)
  }
  let initialValues = Array(repeating: 0, count: capacity + 1)
  let maxValues = items.reduce(initialValues) { prev, item in
    let padding = repeatElement(Int.min, count: item.weight)
    let skip = prev
    let take = chain(padding, prev.lazy.map { $0 + item.value })

    // 容量ごとに 2 通りの価値をもらい、大きい方を選ぶ
    return zip(skip, take).map(max)
  }
  print(maxValues[capacity])
}

main()
```

[D の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_d) ・ [一覧](#一覧) ・ [次の解法へ　配る DP](#knapsack-push)

<a id="knapsack-push"></a>

### 配る DP

同じ表を容量 4 の列から見る。重さ 2、価値 1 の品物を取ると、容量 6 の列に価値 `2 + 1 = 3` を配る。取らない場合の価値 2 は、すでに容量 6 の列にある。

`dp.indices.dropLast(item.weight)` で、配り先が容量 6 に収まる列 0〜4 を選ぶ。

`reduce(into:)` で同じ行を更新するので、`reversed()` で **容量の大きい方から** 配る。小さい方からだと、最初の品物 `(3, 1)` だけで 0 → 3 → 6 と配れてしまい、同じ品物を 2 回取ることになる。

```swift
// EDPC D - Knapsack 1（配る DP）
import AcFoundation

func main() {
  let (n, capacity): (Int, Int) = stdin()
  let items = (0..<n).map { _ in
    (weight: Int.stdin, value: Int.stdin)
  }
  let initialValues = Array(repeating: 0, count: capacity + 1)
  let maxValues = items.reduce(into: initialValues) { dp, item in
    for from in dp.indices.dropLast(item.weight).reversed() {
      let to = from + item.weight
      let skip = dp[to]
      let take = dp[from] + item.value

      // 品物を取ったときの価値を配り、大きい方を残す
      dp[to] = max(skip, take)
    }
  }
  print(maxValues[capacity])
}

main()
```

[D の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_d) ・ [一覧](#一覧) ・ [次へ　E - Knapsack 2](#dp-e)

<a id="dp-e"></a>

## [E - Knapsack 2](https://atcoder.jp/contests/dp/tasks/dp_e?lang=ja)

容量 W は最大 10⁹、全品物の価値の和 V は最大 10⁵。[D のもらう DP](#knapsack-pull) の表の列を容量から価値に替え、`prev[j]` を総価値が **ちょうど j** になる最小重量とする。初めは価値 0 だけを重さ 0 で作れるので、初期行は `[0]` になる。

容量 6 で、D と同じ `(3, 1)`、`(4, 2)` に `(2, 1)` を加える。今度は価値の分だけ `take` を右に 1 列ずらし、重量に 2 を足す。

| 価値 | 0 | 1 | 2 | 3 | 4 |
|---|---:|---:|---:|---:|---:|
| 取らない `skip` | 0 | 3 | **4** | — | — |
| 取る `take` | — | **2** | 5 | **6** | — |
| `zip(skip, take).map(min)` | 0 | 2 | 4 | 6 | — |

価値 1 なら取る方が軽く、価値 2 なら取らない方が軽い。`skip` の右と `take` の左に `capacity + 1` を補い、容量を超える値はすべて表の — とした。

`minWeights` のうち容量に収まる最後の列を `lastIndex` で探す。**列番号がそのまま答え** で、この例では 3 になる。

```swift
// EDPC E - Knapsack 2
import AcFoundation
import Algorithms

func main() {
  let (n, capacity): (Int, Int) = stdin()
  let items = (0..<n).map { _ in
    (weight: Int.stdin, value: Int.stdin)
  }
  let minWeights = items.reduce([0]) { prev, item in
    let padding = repeatElement(capacity + 1, count: item.value)
    let skip = chain(prev, padding)
    let take = chain(padding, prev.lazy.map { $0 + item.weight })

    // 価値ごとに 2 通りの重量をもらい、小さい方を選ぶ
    return zip(skip, take).map(min)
  }
  print(minWeights.lastIndex { $0 <= capacity }!)
}

main()
```

[E の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_e) ・ [一覧](#一覧) ・ [次へ　F - LCS](#dp-f)

[ABC208 D](https://atcoder.jp/contests/abc208/tasks/abc208_d?lang=ja) のワーシャルフロイド法でも、今の経路と新しい経由地を通る経路を `zip(...).map(min)` で比べられる。各段階の最短距離を全て足すため、外側で `.lazy.reductions` を使う。

<a id="dp-f"></a>

## [F - LCS](https://atcoder.jp/contests/dp/tasks/dp_f?lang=ja)

2 つの文字列に共通する最長の部分列（LCS）を 1 つ出力する。文字列 a、b の長さを N、M とし、それぞれの先頭 i 文字と先頭 j 文字の LCS の長さを `dp[i][j]` とする。片方が空なら長さは 0。

外側の `reductions` が直前の行 `prev` を、内側が左隣の値 `left` を渡す。`b[j]` に対応する列は `j + 1` なので、左上の `diagonal` は `prev[j]`、真上の `up` は `prev[j + 1]` になる。

例えば `a = "ab"`、`b = "acb"` なら、次の表がそのまま戻り値になる。

| a の接頭辞 ＼ b の接頭辞 | 空 | a | ac | acb |
|---|---:|---:|---:|---:|
| 空 | 0 | 0 | 0 | 0 |
| a | 0 | 1 | 1 | 1 |
| ab | 0 | 1 | 1 | 2 |

表の最初の行と列は、外側と内側の `reductions` の初期値から得られる。内側では次の行の計算に使う各列の値を、外側では LCS の復元に使う各行を残す。

長さだけを求めるなら、外側を `a.reduce(zero)` に替え、最後の行の末尾を読めばよい。内側はそのままで、表の作業領域は O(NM) から O(M) になる。

復元では `a` を末尾から調べる。`dp[i + 1][j] > dp[i][j]` なら、`a[i]` を除くと LCS が短くなるので、この文字を採用する。長さが変わらなければ読み飛ばせる。

採用した文字は `b[..<j]` にも必ずある。`lastIndex(of:)` で一番右の一致を選ぶと、それより前の文字に使える範囲が最も広くなる。次はその位置より左だけを探すので、復元全体で O(N + M) 時間となる。

```swift
// EDPC F - LCS
import AcFoundation
import Algorithms

func main() {
  let a = [UInt8].stdin
  let b = [UInt8].stdin
  let zero = Array(repeating: 0, count: b.count + 1)
  let dp = a.reductions(zero) { prev, letter in
    b.indices.reductions(0) { left, j in
      let diagonal = prev[j]
      let up = prev[j + 1]

      // 一致なら左上から長さをもらって 1 延ばし、違えば左と上の長い方を選ぶ
      return letter == b[j] ? diagonal + 1 : max(left, up)
    }
  }

  var j = b.count
  var answer = [UInt8]()
  for i in a.indices.reversed() where dp[i + 1][j] > dp[i][j] {
    j = b[..<j].lastIndex(of: a[i])!
    answer.append(a[i])
  }
  print(String(decoding: answer.reversed(), as: UTF8.self))
}

main()
```

[F の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_f) ・ [一覧](#一覧) ・ [次へ　G - Longest Path](#dp-g)

<a id="dp-g"></a>

## [G - Longest Path](https://atcoder.jp/contests/dp/tasks/dp_g?lang=ja)

有向非巡回グラフ（DAG）の最長路の長さを辺数で求める。頂点番号は 0 始まりにそろえる。

例えば辺が 0 → 1、1 → 2、0 → 2 の 3 本なら、最長路は 0 → 1 → 2 の 2 辺。**0 から**の長さとして求めることも、**2 まで**の長さとして求めることもできる。

どの辺でも出発点が行き先より先に来る並びを、トポロジカル順と呼ぶ。両解法に共通の `readDAG()` は、各頂点の行き先 `outgoing` と、この順に並べた頂点列 `order` を返す。上の例なら `order` は `[0, 1, 2]` になる。

<a id="longest-pull"></a>

### もらう DP

`dp[from]` は、**その頂点から** 何辺進めるかを表す。行き先の値が先に欲しいので、`order.reversed()` で 2、1、0 の順に計算する。

行き止まりの 2 では 0。頂点 1 では 2 へ進んで 1。頂点 0 では 1 経由の `1 + 1` と 2 へ直行する `0 + 1` の大きい方を選ぶ。

```swift
// EDPC G - Longest Path（もらう DP）
import AcFoundation

func main() {
  let (outgoing, order) = readDAG()
  let start = Array(repeating: 0, count: order.count)
  let lengths = order.reversed().reduce(into: start) { dp, from in
    // 行き先から長さをもらい、1 辺足して最長のものを選ぶ
    dp[from] = outgoing[from].map { to in dp[to] + 1 }.max() ?? 0
  }
  print(lengths.max()!)
}

func readDAG() -> (outgoing: [[Int]], order: [Int]) {
  let (n, m): (Int, Int) = stdin()
  var outgoing = Array(repeating: [Int](), count: n)
  var inDegrees = Array(repeating: 0, count: n)
  for _ in 0..<m {
    let from = Int.stdin - 1
    let to = Int.stdin - 1
    outgoing[from].append(to)
    inDegrees[to] += 1
  }

  var order = outgoing.indices.filter { inDegrees[$0] == 0 }
  for i in 0..<n {
    for to in outgoing[order[i]] {
      inDegrees[to] -= 1
      if inDegrees[to] == 0 { order.append(to) }
    }
  }
  return (outgoing, order)
}

main()
```

[G の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_g) ・ [一覧](#一覧) ・ [次の解法へ　配る DP](#longest-push)

<a id="longest-push"></a>

### 配る DP

`dp[to]` は、**その頂点まで** の最長路の長さ。`order` の順に、まず 0 から 1 と 2 に長さ 1 を配る。次に 1 から 2 に長さ 2 を配ると、`dp[2]` が 1 から 2 に更新される。

```swift
// EDPC G - Longest Path（配る DP）
import AcFoundation

func main() {
  let (outgoing, order) = readDAG()
  let start = Array(repeating: 0, count: order.count)
  let lengths = order.reduce(into: start) { dp, from in
    for to in outgoing[from] {
      // ここまでの長さに 1 辺足して配り、行き先ごとに長い方を残す
      dp[to] = max(dp[to], dp[from] + 1)
    }
  }
  print(lengths.max()!)
}

func readDAG() -> (outgoing: [[Int]], order: [Int]) {
  let (n, m): (Int, Int) = stdin()
  var outgoing = Array(repeating: [Int](), count: n)
  var inDegrees = Array(repeating: 0, count: n)
  for _ in 0..<m {
    let from = Int.stdin - 1
    let to = Int.stdin - 1
    outgoing[from].append(to)
    inDegrees[to] += 1
  }

  var order = outgoing.indices.filter { inDegrees[$0] == 0 }
  for i in 0..<n {
    for to in outgoing[order[i]] {
      inDegrees[to] -= 1
      if inDegrees[to] == 0 { order.append(to) }
    }
  }
  return (outgoing, order)
}

main()
```

[G の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_g) ・ [一覧](#一覧) ・ [次の解法へ　層ごとの計算](#longest-layers) ・ [次の問題へ　H](#dp-h)

<a id="longest-layers"></a>

### `reductions` で層ごとに計算する

最長路の長さだけなら、`dp` の配列を省ける。入次数（入ってくる辺の本数）が 0 の頂点を第 0 層とし、今の層から出る辺を取り除く。最後の入辺が消えた頂点を次の層に入れると、その層の番号がその頂点までの最長路の長さになる。

`reductions` で、初期値を含めて N 層作る。上の例では `[[0], [1], [2]]` となる。末尾に空の層が並ぶ場合もあるので、`lastIndex` で最後の空でない層の番号を求める。

```swift
// EDPC G - Longest Path（層ごとの計算）
import AcFoundation
import Algorithms

func main() {
  let (n, m): (Int, Int) = stdin()
  let edges = (0..<m).map { _ in
    (from: Int.stdin - 1, to: Int.stdin - 1)
  }
  let outgoing = edges.grouped(by: \.from)
  var inDegrees = edges
    .reduce(into: Array(repeating: 0, count: n)) { counts, edge in
      counts[edge.to] += 1
    }
  let sources = (0..<n).filter { inDegrees[$0] == 0 }
  let layers = (1..<n).reductions(sources) { layer, _ in
    layer.lazy
      .flatMap { outgoing[$0] ?? [] }
      .compactMap { _, v in
        inDegrees[v] -= 1

        // 最後の入辺が消えた頂点だけを次の層に入れる
        return inDegrees[v] == 0 ? v : nil
      }
  }
  print(layers.lastIndex { !$0.isEmpty }!)
}

main()
```

[G の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_g) ・ [一覧](#一覧) ・ [次へ　H - Grid 1](#dp-h)

<a id="dp-h"></a>

## [H - Grid 1](https://atcoder.jp/contests/dp/tasks/dp_h?lang=ja)

格子の左上から壁を避け、右か下に 1 マスずつ進む。右下までの経路数を 10⁹ + 7 で割った余りを求める。

状態はマスの座標。そこまでの経路数は、壁なら 0、空きマスなら真上と左隣の経路数の和になる。始点の真上にだけ仮想的に 1 通りを置くと、始点にも同じ漸化式を使える。

外側の `grid.reduce` は、盤面の各行 `row` と直前の行の経路数 `prev` から、今の行の経路数を求める。必要なのは最後の行の右端の値だけ。盤面 `grid` の保持に O(HW)、経路数の計算に O(W) の領域を使う。

内側の `zip` は、真上の経路数 `up` と今のマスの文字 `cell` を組にする。`reductions` の累積値 `left` は左隣の経路数。壁なら 0、それ以外なら `left + up` を法で割った余りが今のマスの経路数になる。初期値 0 が各行の左端に残るので、次の行では `dropFirst()` で外して列を揃える。

```swift
// EDPC H - Grid 1
import AcFoundation
import Algorithms

func main() {
  let (h, w): (Int, Int) = stdin()
  let grid = [String].stdin(rows: h, columns: w)
  let mod = 1_000_000_007
  let start = [0, 1] + repeatElement(0, count: w - 1)
  let last = grid.reduce(start) { prev, row in
    zip(prev.dropFirst(), row).reductions(0) { left, pair in
      let (up, cell) = pair
      if cell == "#" { return 0 }

      // 空きマスでは左と上から経路数をもらって足す
      return (left + up) % mod
    }
  }
  print(last[w])
}

main()
```

[H の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_h) ・ [一覧](#一覧) ・ [次へ　I - Coins](#dp-i)

<a id="dp-i"></a>

## [I - Coins](https://atcoder.jp/contests/dp/tasks/dp_i?lang=ja)

コインごとに表の出る確率が与えられる。独立に 1 枚ずつ投げたとき、表が裏より多く出る確率を求める。

i 枚投げて表がちょうど k 枚出る確率を `dp[i][k]` とする。`reduce` の累積値 `prev` はこの確率分布 1 行分。0 枚なら表は必ず 0 枚なので、初期値は `[1.0]` になる。

`prev` の両端に 0 を補うと、`adjacentPairs()` が表の枚数 k − 1 と k の確率を `(oneFewer, same)` の組で渡す。表が出る確率を `heads`、裏が出る確率を `tails` とすれば、更新式は `oneFewer * heads + same * tails`。最後に `distribution` の過半数に当たる項を足す。

```swift
// EDPC I - Coins
import AcFoundation
import Algorithms

func main() {
  let n = Int.stdin
  let probabilities = [Double].stdin(columns: n)
  let distribution = probabilities.reduce([1.0]) { prev, heads in
    let tails = 1 - heads
    let padded = [0.0] + prev + [0.0]
    return padded.adjacentPairs().map { oneFewer, same in
      // 表なら 1 枚少ない列、裏なら同じ列から確率をもらって足す
      oneFewer * heads + same * tails
    }
  }
  print(distribution.dropFirst(n / 2 + 1).reduce(0, +))
}

main()
```

[I の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_i) ・ [一覧](#一覧) ・ [次へ　J - Sushi](#dp-j)

<a id="dp-j"></a>

## [J - Sushi](https://atcoder.jp/contests/dp/tasks/dp_j?lang=ja)

毎回 N 枚の皿から等確率で 1 枚選び、寿司があれば 1 個食べる。全て食べ終わるまでに皿を選ぶ回数の期待値を求める。

寿司が 1、2、3 個残っている皿の枚数をそれぞれ $i,j,k$ とする。各状態への遷移確率は、この 3 つの枚数だけで決まる。状態 $(i,j,k)$ からの残りの操作回数の期待値を $E(i,j,k)$ とすると、境界条件は $E(0,0,0)=0$。

次の 1 回で空皿を引く確率は $(N-i-j-k)/N$。空皿なら同じ状態に戻る。今回の 1 回に、各遷移先での期待値を遷移確率で重み付けして足す。自己遷移の項を左辺に移し、両辺に N を掛けて整理すると、$i+j+k>0$ のとき

$$
E(i,j,k) = \frac{N + iE(i-1,j,k) + jE(i+1,j-1,k) + kE(i,j+1,k-1)}{i+j+k}.
$$

空でない皿の枚数 `nonempty` が 0 なら期待値は 0。そうでなければ、係数が 0 の項を省いて上の式を計算する。k、j、i の順に外側からループを組み、それぞれ昇順に計算する。`reductions` は i を動かして 1 行を作る。

| 選んだ皿 | 遷移先の期待値 | コードでの参照先 |
|---|---|---|
| 残り 1 個 | $E(i-1,j,k)$ | 今の行の累積値 `fewerOnes` |
| 残り 2 個 | $E(i+1,j-1,k)$ | 同じ k で更新済みの `fewerTwos[i + 2]` |
| 残り 3 個 | $E(i,j+1,k-1)$ | まだ k − 1 の値が残る `fewerThrees[i + 1]` |

後で別の行から i の異なる複数の項を参照するので、`reductions` で 1 行分を残す。各行では i = 0 の項もクロージャで計算する。先頭に `reductions` の初期値 `0.0` が入る分、$E(i,j,k)$ の格納先は `rows[j][i + 1]` になる。

初めに寿司が何個載っているかで皿を分け、`reduce(into:)` で枚数を数える。最初は空皿がないので、`j = plates[2]`、`k = plates[3]` とすると、`i = n - j - k`。これはちょうどその行の末尾に当たるので、答えは `rows[plates[2]].last!` で取り出せる。

```swift
// EDPC J - Sushi
import AcFoundation
import Algorithms

func main() {
  let n = Int.stdin
  let plates = [Int].stdin(columns: n)
    .reduce(into: [0, 0, 0, 0]) { counts, sushi in
      counts[sushi] += 1
    }
  var rows = Array(repeating: [Double](), count: n + 2)
  for k in 0...plates[3] {
    for j in 0...(plates[2] + plates[3] - k) {
      let fewerTwos = j > 0 ? rows[j - 1] : []
      let fewerThrees = rows[j + 1]
      rows[j] = (0...(n - j - k)).reductions(0.0) { fewerOnes, i in
        let nonempty = i + j + k
        if nonempty == 0 { return 0 }

        // 1 個食べた後の状態から期待値をもらい、該当する皿の枚数を掛ける
        let fromOne = Double(i) * fewerOnes
        let fromTwo = j > 0 ? Double(j) * fewerTwos[i + 2] : 0
        let fromThree = k > 0 ? Double(k) * fewerThrees[i + 1] : 0
        return (Double(n) + fromOne + fromTwo + fromThree) / Double(nonempty)
      }
    }
  }
  print(rows[plates[2]].last!)
}

main()
```

[J の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_j) ・ [一覧](#一覧) ・ [次へ　K - Stones](#dp-k)

<a id="dp-k"></a>

## [K - Stones](https://atcoder.jp/contests/dp/tasks/dp_k?lang=ja)

K 個の石がある山から、2 人が交互に石を取る。1 回に取れる個数は N 通りで、取れなくなった側が負ける。両者が最善を尽くしたとき、先手と後手のどちらが勝つかを求める。

`win[remaining]` は残り `remaining` 個で手番の人が勝てるかを表す。石がなければ負けなので、初期値は `[false]`。

`reduce(into:)` で石の少ない局面から勝敗を追記する。`take` 個取れるなら `win[remaining - take]` はすでに表にある。相手が負ける手を 1 つ見つけた時点で `contains` は探索を終える。

```swift
// EDPC K - Stones
import AcFoundation

func main() {
  let (n, k): (Int, Int) = stdin()
  let moves = [Int].stdin(columns: n)
  let win = (1...k).reduce(into: [false]) { win, remaining in
    // 石を取った後の局面から勝敗をもらい、相手が負ける手を探す
    let canWin = moves.contains { take in
      take <= remaining && !win[remaining - take]
    }

    win.append(canWin)
  }
  print(win[k] ? "First" : "Second")
}

main()
```

[K の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_k) ・ [一覧](#一覧) ・ [次へ　L - Deque](#dp-l)

<a id="dp-l"></a>

## [L - Deque](https://atcoder.jp/contests/dp/tasks/dp_l?lang=ja)

2 人が交互に数列の左端か右端を取り、その値を自分の得点にする。両者が最善を尽くしたときの「先手の得点 − 後手の得点」を求める。

残っている区間 $[l,r]$ を状態とする区間 DP を考える。$D(l,r)$ は、この区間から得る「手番側の得点 − 相手の得点」の最適値。1 個なら $D(r,r)=a_r$。どちらの端を取っても残りは相手の手番なので、残りの区間の得点差を引く。

$$
D(l,r) = \max(a_l - D(l+1,r),\; a_r - D(l,r-1)).
$$

外側の `reduce` で右端 r を 0 から増やし、直前の行を `prev` として受け取る。内側の `reductions` は左端 l を r から 0 へ動かし、長さ 1 の値 `a[r]` から新しい行を作る。

左端を取った後の相手の得点差 $D(l+1,r)$ は、今の行ですでに求めた `afterLeft`。右端を取った後の $D(l,r-1)$ は、前の行から `zip` で左端の値 `left` と組にした `afterRight`。自分が取る値からそれぞれを引くと、自分から見た得点差 `takeLeft` と `takeRight` になる。

r = 0 では `zip` が空なので、初期値だけの行 `[a[0]]` ができる。

`[10, 80, 90, 30]` なら、右端を増やすたびに `[10]`、`[80, 70]`、`[90, 10, 20]`、`[30, 60, 20, 10]` と並ぶ。

```swift
// EDPC L - Deque
import AcFoundation
import Algorithms

func main() {
  let n = Int.stdin
  let a = [Int].stdin(columns: n)
  let row = a.indices.reduce([Int]()) { prev, r in
    let right = a[r]
    return zip(a[..<r].reversed(), prev)
      .reductions(right) { afterLeft, pair in
        let (left, afterRight) = pair

        // 残る区間から相手の得点差をもらい、自分が取る値から引く
        let takeLeft = left - afterLeft
        let takeRight = right - afterRight
        return max(takeLeft, takeRight)
      }
  }
  print(row.last!)
}

main()
```

[L の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_l) ・ [一覧](#一覧) ・ [次へ　M - Candies](#dp-m)

<a id="dp-m"></a>

## [M - Candies](https://atcoder.jp/contests/dp/tasks/dp_m?lang=ja)

K 個の飴を N 人の子どもに全て配る。子どもごとに受け取れる上限があるとき、配り方の総数を 10⁹ + 7 で割った余りを求める。

先頭 i 人に合計 j 個配る方法を `dp[i][j]` 通りとする。次の子が 0〜`cap` 個受け取れるなら、`dp[i + 1][j]` は前の行の `max(0, j - cap)` 列から j 列までの通り数をもらって足す。

`reductions` の累積値 `windowSum` は、今の行の j − 1 列目で求めた区間和。区間を右に 1 列ずらすと、新たに `prev[j]` が入り、`j > cap` なら `prev[j - cap - 1]` が外れる。この 2 項を `entering`、`leaving` とすれば、更新式は `windowSum + entering - leaving` になる。

例えば K = 3 で、子ども 2 人の上限が順に 1 個、2 個なら、行は次のように変わる。

| 処理済みの人数 | 0 個 | 1 個 | 2 個 | 3 個 |
|---|---:|---:|---:|---:|
| 0 人 | 1 | 0 | 0 | 0 |
| 1 人 | 1 | 1 | 0 | 0 |
| 2 人 | 1 | 2 | 2 | 1 |

2 人目に配るとき、合計 2 個の列では、1 人目の 0〜2 個の列を足して `1 + 1 + 0 = 2` 通りになる。こうして次の子の計算で各列を使うので、内側の `reductions` で 1 行を作る。合計 0 個の配り方はいつでも 1 通り。これを初期値にすると K = 0 でも行が 1 要素残る。

外側の `reduce` は子どもを 1 人ずつ増やす。次の行ができれば前の行を手放せるので、最後に `[1, 2, 2, 1]` だけを受け取ればよい。

```swift
// EDPC M - Candies
import AcFoundation
import Algorithms

func main() {
  let (n, k): (Int, Int) = stdin()
  let limits = [Int].stdin(columns: n)
  let mod = 1_000_000_007
  let start = [1] + Array(repeating: 0, count: k)
  let last = limits.reduce(start) { prev, cap in
    prev.indices.dropFirst().reductions(1) { windowSum, j in
      let entering = prev[j]
      let leaving = j > cap ? prev[j - cap - 1] : 0

      // 前の行から通り数をもらう範囲を右に 1 列ずらす
      return (windowSum + entering - leaving + mod) % mod
    }
  }
  print(last[k])
}

main()
```

[M の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_m) ・ [一覧](#一覧) ・ [次へ　N - Slimes](#dp-n)

<a id="dp-n"></a>

## [N - Slimes](https://atcoder.jp/contests/dp/tasks/dp_n?lang=ja)

隣り合う 2 匹のスライムを合体させるたびに、2 匹の大きさの和を支払う。最後の 1 匹にまとめる費用を最小にしたい。

`rows[len][left]` を、左端 `left` から `len` 匹を 1 匹にまとめる最小費用とする。長さをそのまま添字に使うため、0 行目は空、1 行目はすべて 0 で始める。

最後に合体する 2 匹を、左の k 匹と右の len − k 匹から作る。左右をそれぞれ 1 匹にする費用の和 `leftCost + rightCost` は分け方で変わるので、`reduce(Int.max)` で最小値 `splitCost` を求める。

最後の合体費用 `mergeCost` は分け方にかかわらず区間全体の大きさだ。`sizes.reductions(0, +)` で累積和を残しておくと、`prefixSums[left + len] - prefixSums[left]` で求まる。

分ける位置によって長さ 1 から len − 1 までの行を参照する。外側は `reduce(into:)` で完成した行を追記し、**表全体を 1 個の累積値** として引き継ぐ。

```swift
// EDPC N - Slimes
import AcFoundation
import Algorithms

func main() {
  let n = Int.stdin
  let sizes = [Int].stdin(columns: n)
  let prefixSums = sizes.reductions(0, +)

  let initial: [[Int]] = [[], Array(repeating: 0, count: n)]
  let table = (2...n).reduce(into: initial) { rows, len in
    let next: [Int] = (0...(n - len)).map { left in
      let splitCost = (1..<len).reduce(Int.max) { best, k in
        let leftCost = rows[k][left]
        let rightCost = rows[len - k][left + k]

        // 左右の区間から費用をもらい、合計が最小の分け方を選ぶ
        return min(best, leftCost + rightCost)
      }
      let mergeCost = prefixSums[left + len] - prefixSums[left]
      return splitCost + mergeCost
    }
    rows.append(next)
  }
  print(table[n][0])
}

main()
```

[N の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_n) ・ [一覧](#一覧) ・ [次へ　O - Matching](#dp-o)

<a id="dp-o"></a>

## [O - Matching](https://atcoder.jp/contests/dp/tasks/dp_o?lang=ja)

男女 N 人ずつを、相性のよいペア N 組に分ける。完全マッチングの個数を 10⁹ + 7 で割った余りを求める。

男性を先頭から順に処理する。ペアを組んだ女性の集合 S を状態とし、先頭の $|S|$ 人の男性と S の女性を組み合わせる通り数を求める。空集合では 1 通り。集合はビットマスクで表す。

集合 `used` から、最後の男性とペアを組む女性を 1 人選ぶ。男性の添字は 0 始まりなので `lastMan = used.nonzeroBitCount - 1`。この男性と相性のよい女性の集合が `allowed[lastMan]` だから、候補は `allowed[lastMan] & used` で求まる。

`choices & -choices` で、候補のうち最下位のビット `partner` を取り出す。その女性を除いた集合 `previous = used ^ partner` から `dp[previous]` 通りをもらい、`choices ^= partner` で候補から外す。どの遷移元も `used` より小さいので、ビットマスクを昇順に処理すれば `reduce(into:)` で表の末尾に答えを追加できる。

1 つの集合で足すのは最大 21 項で、各項は 10⁹ + 7 未満。64 ビットの `Int` に収まるので、余りは全て足してから 1 回だけ取る。

```swift
// EDPC O - Matching
import AcFoundation

func main() {
  let n = Int.stdin
  let size = 1 << n
  let mod = 1_000_000_007
  let allowed = [[Int]].stdin(rows: n, columns: n)
    .map { row in
      row.indices.reduce(0) { mask, j in mask | (row[j] << j) }
    }
  let dp = (1..<size).reduce(into: [1]) { dp, used in
    let lastMan = used.nonzeroBitCount - 1
    var choices = allowed[lastMan] & used
    var ways = 0
    while choices != 0 {
      let partner = choices & -choices
      let previous = used ^ partner

      // 最後の男性の相手を除いた集合から、組み方の数をもらって足す
      ways += dp[previous]
      choices ^= partner
    }
    dp.append(ways % mod)
  }
  print(dp[size - 1])
}

main()
```

[O の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_o) ・ [一覧](#一覧) ・ [次へ　P - Independent Set](#dp-p)

<a id="dp-p"></a>

## [P - Independent Set](https://atcoder.jp/contests/dp/tasks/dp_p?lang=ja)

木の各頂点を白か黒に塗り、隣り合う頂点がともに黒になることを禁止する。黒い頂点の集合は独立集合になる。塗り方の総数を 10⁹ + 7 で割った余りを求める。

木に根を定め、頂点 u とその色を状態とする。`dp[u]` は u を根とする部分木の塗り方を、u が白の場合と黒の場合に分けた組。子から親の順に計算する。

`readTree` は頂点 0 を根として、親から子の順に頂点を `order` に並べる。子 v を見つけたら `neighbors[v]` から親 u を取り除く。こうして各頂点の子だけを残した配列が `children` になる。`removeAll` で各リストを走査するのは 1 回ずつなので、全体で O(N) 時間。`order.reversed()` の順に処理すれば、親を調べるときには子の値が全て求まっている。

子を順に処理する `reduce` の初期値は `(white: 1, black: 1)`。頂点 u だけなら、どちらの色でも 1 通りになる。これまでの塗り方を `parent`、次に加える子 v の部分木の塗り方を `child` とする。

u が白なら子はどちらの色でもよいので、`parent.white` に `child.white + child.black` を掛ける。u が黒なら子は白に限られるので、`parent.black` に `child.white` を掛ける。u の色を固定すれば、各部分木の塗り方は独立に選べるからだ。

親に渡すのは、子を全て処理した後の組だけでよい。葉では初期値がそのまま残る。[V](#dp-v) では、子ごとに異なる値を渡すために途中の積も使う。

```swift
// EDPC P - Independent Set
import AcFoundation

func main() {
  let n = Int.stdin
  let m = 1_000_000_007
  let (children, order) = readTree(n)

  let leaf = (white: 1, black: 1)
  var dp = Array(repeating: leaf, count: n)
  for u in order.reversed() {
    dp[u] = children[u].reduce(leaf) { parent, v in
      let child = dp[v]

      // 子から塗り方の数をもらう。親が白なら両色、黒なら白だけ
      return (
        white: parent.white * (child.white + child.black) % m,
        black: parent.black * child.white % m
      )
    }
  }
  print((dp[0].white + dp[0].black) % m)
}

func readTree(_ n: Int) -> (children: [[Int]], order: [Int]) {
  var neighbors = Array(repeating: [Int](), count: n)
  for _ in 1..<n {
    let (u, v) = (Int.stdin - 1, Int.stdin - 1)
    neighbors[u].append(v)
    neighbors[v].append(u)
  }

  var order = [0]
  for i in 0..<n {
    let u = order[i]
    for v in neighbors[u] { neighbors[v].removeAll { $0 == u } }
    order += neighbors[u]
  }
  return (neighbors, order)
}

main()
```

[P の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_p) ・ [一覧](#一覧) ・ [次へ　Q - Flowers](#dp-q)

<a id="dp-q"></a>

## [Q - Flowers](https://atcoder.jp/contests/dp/tasks/dp_q?lang=ja)

横一列の花を何本か残し、左から右へ高さが単調に増加するようにする。残した花の美しさの合計を最大にしたい。

最後に残す花の位置 i を状態とし、花 i で終わる増加部分列の美しさの最大値を $dp[i]$ とする。花 i だけを選ぶ場合も含めると、漸化式は次のようになる。

$$
dp[i]=a_i+\max\bigl(\{0\}\cup\{dp[j]\mid j<i,\ h_j<h_i\}\bigr).
$$

花 i の直前に選べるのは、i より左にあって高さも低い花 j だ。候補の $dp[j]$ の最大値を `bestLower` とし、候補がなければ 0 とする。以下の 2 つの解法はどちらも、`bestLower + beauty[i]` で花 i を末尾に加える。答えは $dp[i]$ の最大値だ。

### 分割統治を使う場合

花の添字を高さの昇順に並べた配列を `byHeight` とする。`partitioned` で高さ順を保ったまま、元の位置が `i < mid` の左半分と `i >= mid` の右半分に分け、左半分を先に解く。

左半分から右半分への遷移では、位置の条件を満たしている。あとは高さを比べればよい。そこで元の `byHeight` を低い順にたどり、左半分の花に出会ったときだけ `best` の累積最大値を更新する。

`reductions` は初期値 0 から始まる。`zip(byHeight, prefix)` で花 i と組になるのは、**その花を処理する直前** の最大値だ。高さは全て異なるので、右半分の花 i は、左半分のうち花 i より低い花からだけ最大値 `bestLower` をもらう。花 i の美しさを足した `endingHere` と、既存の `best[i]` の大きい方を残す。最大値はその場で使うので `.lazy.reductions` で足りる。

右半分の `best` を更新したら、右半分の中での遷移を再帰的に処理する。分割と累積最大値の計算は、再帰の各深さで合計 O(N) 時間になる。

```swift
// EDPC Q - Flowers（分割統治）
import AcFoundation
import Algorithms

func main() {
  let n = Int.stdin
  let height = [Int].stdin(columns: n)
  let beauty = [Int].stdin(columns: n)
  var best = beauty
  var order = Array(repeating: 0, count: n)
  for i in height.indices { order[height[i] - 1] = i }

  func solve(_ byHeight: [Int], _ lo: Int, _ hi: Int) {
    guard hi - lo > 1 else { return }
    let mid = (lo + hi) / 2
    let (left, right) = byHeight.partitioned { $0 >= mid }
    solve(left, lo, mid)
    let prefix = byHeight.lazy.reductions(0) { bestLower, i in
      i < mid ? max(bestLower, best[i]) : bestLower
    }
    for (i, bestLower) in zip(byHeight, prefix) where i >= mid {
      // 左半分の低い花から最大値をもらい、花 i の美しさを足す
      let endingHere = bestLower + beauty[i]
      best[i] = max(best[i], endingHere)
    }
    solve(right, mid, hi)
  }

  solve(order, 0, n)
  print(best.max()!)
}

main()
```

[Q の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_q) ・ [一覧](#一覧) ・ [次の解法へ](#セグメント木を使う場合)

### セグメント木を使う場合

今度は花を左から順に処理する。高さ 1 から N をそのまま添字に使うと、花 i より低い高さの範囲は `1..<height[i]` になる。この範囲の最大値 `bestLower` を `tree.prod(1, height[i])` で求め、`beauty[i]` を足せば、花 i で終わる部分列の最適値 `endingHere` が得られる。高さは全て異なるので、そのまま `height[i]` の位置に登録できる。

最後の花で終わる部分列が最適とは限らない。そこで `reduce` には、これまでの全ての終点に対する最大値 `best` を引き継がせる。例えば高さが `[2, 1]`、美しさが `[10, 3]` なら、最後の `endingHere` は 3 でも答えは 10 になる。どちらの解法も時間 O(N log N)、作業領域 O(N)。

```swift
// EDPC Q - Flowers（セグメント木）
import AcFoundation
@preconcurrency import AtCoder

enum Maximum: SegTreeOperation {
  static let op: Op = max
  static let e = 0
}

func main() {
  let n = Int.stdin
  let height = [Int].stdin(columns: n)
  let beauty = [Int].stdin(columns: n)
  var tree = SegTree<Maximum>(n + 1)
  let answer = height.indices.reduce(0) { best, i in
    let bestLower = tree.prod(1, height[i])

    // 左にある低い花から最大値をもらい、花 i の美しさを足す
    let endingHere = bestLower + beauty[i]

    tree.set(height[i], endingHere)
    return max(best, endingHere)
  }
  print(answer)
}

main()
```

[Q の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_q) ・ [一覧](#一覧) ・ [次へ　R - Walk](#dp-r)

<a id="dp-r"></a>

## [R - Walk](https://atcoder.jp/contests/dp/tasks/dp_r?lang=ja)

有向グラフで、ちょうど K 本の辺をたどる歩き方を数える。始点と終点は自由で、同じ辺を何度通ってもよい。求めるのは総数を 10⁹ + 7 で割った余り。

状態は歩数と終点。各頂点で終わる歩き方の数を行ベクトルに並べると、1 歩進む遷移は隣接行列 A を右から掛けることに対応する。どの頂点からも出発できるので、0 歩での各成分は 1。

K は最大 10¹⁸ なので、繰り返し二乗法で K 歩分の遷移をまとめる。`.lazy.reductions` の初期値を A とし、直前の行列を二乗すると、0 始まりの第 i 項は $A^{2^i}$ になる。

`multiply(counts, transitions)` は行ベクトルと行列の積を返す。頂点 `from` までの `counts[from]` 通りに、そこから `to` までの `transitions[from][to]` 通りを掛ける。終点 `to` を固定して `reduce` で足すと、`to` で終わる歩き方の数になる。行列 `power` の各行にこの計算を適用すれば、行列を二乗できる。

例えば 13 = 1 + 4 + 8 なら、1 歩、4 歩、8 歩の行列をこの順に使う。`powers.enumerated()` でビットの位置 `bit` と対応する行列 `power` を組にし、`reduce` で K のそのビットが立っているときだけ行ベクトルに `power` を掛ける。最後に `counts.reduce(0, +)` で全ての終点の通り数を足す。

```swift
// EDPC R - Walk
import AcFoundation
import Algorithms

func main() {
  let (n, k): (Int, Int) = stdin()
  let adjacency = [[Int]].stdin(rows: n, columns: n)
  let mod = 1_000_000_007

  func multiply(_ counts: [Int], _ transitions: [[Int]]) -> [Int] {
    transitions.indices.map { to in
      // 終点を決め、各頂点からそこへ進む歩き方の数をもらって足す
      counts.indices.reduce(0) { sum, from in
        let ways = counts[from] * transitions[from][to]
        return (sum + ways) % mod
      }
    }
  }

  let bits = Int.bitWidth - k.leadingZeroBitCount
  let powers = (1..<bits).lazy.reductions(adjacency) { power, _ in
    power.map { multiply($0, power) }
  }
  let start = Array(repeating: 1, count: n)
  let counts = powers.enumerated().reduce(start) { counts, pair in
    let (bit, power) = pair
    let bitIsSet = (k >> bit) & 1 == 1
    return bitIsSet ? multiply(counts, power) : counts
  }
  print(counts.reduce(0, +) % mod)
}

main()
```

[R の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_r) ・ [一覧](#一覧) ・ [次へ　S - Digit Sum](#dp-s)

<a id="dp-s"></a>

## [S - Digit Sum](https://atcoder.jp/contests/dp/tasks/dp_s?lang=ja)

1 以上 K 以下で、桁和が D の倍数になる整数を数える。求めるのは総数を 10⁹ + 7 で割った余り。

K の桁数を L とし、先頭に 0 を補って全て L 桁として扱う。上位の桁から決める桁 DP で、状態は「決めた桁数」「K の同じ長さの接頭辞より小さいか、一致するか」「桁和を D で割った余り」の組。

外側の `reduce` の累積値は `(lessCounts, equalRemainder)`。`lessCounts[r]` は、K の接頭辞より小さく、桁和の余りが r である接頭辞の個数を表す。K と一致する接頭辞は 1 通りなので、`equalRemainder` にはその桁和の余りだけを持つ。

すでに小さければ、次の桁には 0〜9 のどれでも選べる。余り r に遷移する前の余りは、r − 9 から r までを D で割った余り。`cycled()` で配列を繰り返し、内側の `reductions` で累積和を作ると、`prefix[first + 10] - prefix[first]` が余り `(first + 9) % d` への 10 項の和になる。D が 10 未満なら、同じ余りが現れた回数だけ数えられる。

ここまで K と一致していた接頭辞は 1 通り。K の次の桁が 3 なら、0、1、2 を選んだ分をそれぞれの余りの列に 1 通りずつ配る。3 を選ぶと引き続き K と一致するので、`equalRemainder` を更新する。最後に `last.equalRemainder == 0` なら K 自身の 1 通りを加え、整数 0 の 1 通りを除く。

```swift
// EDPC S - Digit Sum
import AcFoundation
import Algorithms

func main() {
  let k = [UInt8].stdin
  let d = Int.stdin
  let mod = 1_000_000_007
  let start = (lessCounts: Array(repeating: 0, count: d), equalRemainder: 0)
  let last = k.reduce(start) { prev, byte in
    let digit = Int(byte - UInt8(ascii: "0"))
    let prefix = prev.lessCounts.cycled()
      .prefix(d + 9)
      .reductions(0, +)
    var lessCounts = Array(repeating: 0, count: d)

    // すでに小さい分は前の行からもらい、一致していた分は次の余りに配る
    for first in 0..<d {
      let remainder = (first + 9) % d
      lessCounts[remainder] = (prefix[first + 10] - prefix[first]) % mod
    }
    for smallerDigit in 0..<digit {
      let remainder = (prev.equalRemainder + smallerDigit) % d
      lessCounts[remainder] = (lessCounts[remainder] + 1) % mod
    }

    let equalRemainder = (prev.equalRemainder + digit) % d
    return (lessCounts: lessCounts, equalRemainder: equalRemainder)
  }
  let includeK = last.equalRemainder == 0 ? 1 : 0
  print((last.lessCounts[0] + includeK - 1 + mod) % mod)
}

main()
```

[S の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_s) ・ [一覧](#一覧) ・ [次へ　T - Permutation](#dp-t)

<a id="dp-t"></a>

## [T - Permutation](https://atcoder.jp/contests/dp/tasks/dp_t?lang=ja)

1 から N までの順列のうち、隣同士の大小関係が与えられた `<` と `>` の列に一致するものを数える。求めるのは総数を 10⁹ + 7 で割った余り。

長さ i の順列で、末尾が小さい方から数えて順位 j となるもののうち、先頭 i − 1 個の不等号を満たす個数を `prev[j]` とする。順位は 0 始まりで、長さ 1 の初期行は `[1]`。

新しい末尾を順位 j に挿入すると、元の順位が j 以上の数は順位が 1 つ増える。したがって `<` なら元の末尾の順位が j 未満のものを、`>` なら **j 以上** のものを数える。

内側の `reductions` で作る累積和 `prefix` は初期値の 0 を含むので、要素数は新しい順位の個数 i + 1 と一致する。`prefix[j]` は `prev` の先頭 j 項の和、つまり元の末尾の順位が j 未満のものの個数 `smaller` だ。残りの `total - smaller` が、新しい末尾より大きい数で終わっていた順列の個数 `larger` になる。

外側の `reduce` で不等号を 1 個ずつ読み、行を更新する。各行は最大 3,000 項で、各項は 10⁹ + 7 未満。累積和は 64 ビットの `Int` に収まるので、`total - smaller` を計算してから余りを取れる。最終行では末尾がどの順位でもよいので、`last.reduce(0, +)` で合計する。

```swift
// EDPC T - Permutation
import AcFoundation
import Algorithms

func main() {
  let n = Int.stdin
  let signs = String.stdin(columns: n - 1)
  let mod = 1_000_000_007
  let last = signs.reduce([1]) { prev, sign in
    let prefix = prev.reductions(0, +)
    let total = prefix.last!
    return prefix.map { smaller in
      let larger = total - smaller

      // < なら新しい末尾より小さい側、> なら大きい側から個数をもらう
      let count = sign == "<" ? smaller : larger
      return count % mod
    }
  }
  print(last.reduce(0, +) % mod)
}

main()
```

[T の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_t) ・ [一覧](#一覧) ・ [次へ　U - Grouping](#dp-u)

<a id="dp-u"></a>

## [U - Grouping](https://atcoder.jp/contests/dp/tasks/dp_u?lang=ja)

ウサギをいくつかのグループに分け、同じグループに入ったペアの相性の総和を最大にする。

ウサギの集合 S を状態とする部分集合 DP。`groupScores[S]` は S のウサギをまとめて 1 組にした得点、`best[S]` は S を自由に分割したときの最大得点で、空集合ではどちらも 0。

ウサギに 0 から番号を付け、集合をビットマスクで表す。先頭 i 匹について `groupScores` が求まっているとする。ウサギ i を加えると、表の前半は i を含まない集合、後半は同じ集合に i を加えたものになる。

後半で増える得点 `delta` は、i と各メンバーとの相性の和だ。例えば i = 2 で、ウサギ 0、1 との相性がそれぞれ 3、−1 なら、次のようになる。

| 元の集合 | 空集合 | {0} | {1} | {0, 1} |
|---|---:|---:|---:|---:|
| ビットマスク | 00 | 01 | 10 | 11 |
| `delta` | 0 | 3 | −1 | 2 |

相性 x を 1 つ読むたびに `sums + sums.map { $0 + x }` とすれば、`[0]`、`[0, 3]`、`[0, 3, -1, 2]` と部分集合和がビットマスク順に並ぶ。`groupScores` と順序が同じなので、`zip(groupScores, delta).map(+)` がそのまま表の後半になる。

内側の `reduce` で `delta` を作り、外側の `reduce` で `groupScores` を 2 倍の長さにする。ウサギ i を加える処理は $O(2^i)$、得点表の作成全体では $O(2^N)$ となる。

次は `reduce(into:)` で分割の最大得点を求める。先頭 i 匹から選んだ集合 `mask` にウサギ i を加える。`mask` のうち i と別の組にする集合を `rest` と決めると、残りと i で 1 つの組 `group` が決まる。この組の得点と残りの最適な分割の得点を足した `best[rest] + groupScores[group]` が最大になるように `rest` を選ぶ。

`rest` が空の場合が初期候補 `groupScores[bit | mask]` に当たる。どの `rest` も `bit = 1 << i` 未満なので、`best[rest]` はすでに求まっている。先頭 i 匹はそれぞれ「`mask` に含めない」「i と同じ組」「`rest` に含める」の 3 通り。分割の計算全体で $O(3^N)$ 時間となる。

```swift
// EDPC U - Grouping
import AcFoundation

func main() {
  let n = Int.stdin
  let affinity = [[Int]].stdin(rows: n, columns: n)
  let groupScores = (0..<n).reduce([0]) { groupScores, i in
    let delta = affinity[i].prefix(i).reduce([0]) { sums, x in
      sums + sums.map { $0 + x }
    }
    return groupScores + zip(groupScores, delta).map(+)
  }

  let dp = (0..<n).reduce(into: [0]) { best, i in
    let bit = 1 << i
    for mask in 0..<bit {
      var bestScore = groupScores[bit | mask]
      var rest = mask
      while rest != 0 {
        let group = bit | (mask ^ rest)

        // 残りの集合から最大得点をもらい、ウサギ i を含む組の得点を足す
        let score = best[rest] + groupScores[group]
        bestScore = max(bestScore, score)
        rest = (rest - 1) & mask
      }
      best.append(bestScore)
    }
  }
  print(dp.last!)
}

main()
```

[U の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_u) ・ [一覧](#一覧) ・ [次へ　V - Subtree](#dp-v)

<a id="dp-v"></a>

## [V - Subtree](https://atcoder.jp/contests/dp/tasks/dp_v?lang=ja)

木の各頂点 u について、u を含む連結な頂点集合の個数を M で割った余りを求める。

全方位木 DP を使う。隣接する u と v を結ぶ辺を切り、v 側で v を含む連結な頂点集合を数える。これが v から u への寄与で、各頂点が親に渡す値を `toParent`、親から受け取る値を `fromParent` に記録する。

u を含む集合を作るとき、各方向の寄与が x 通りなら、何も選ばない場合を含めて x + 1 通り。各方向の選び方は独立なので、全方向の積が u の答えになる。

[P](#dp-p) と同じ `readTree` で各頂点の子と、親から子への順序を求める。まず逆順にたどり、子 v からもらう `toParent[v]` に何も選ばない 1 通りを足す。全ての子について掛けた値が `toParent[u]` だ。最後の積だけが要るので `reduce(1, include)` を使う。

逆に、親 u から子 v へ渡す `fromParent[v]` には、v だけを除いた積が要る。同じ `include` を今度は左右から `reductions` に渡す。親側の因子 `fromParent[u] + 1` は左の初期値に含める。

例えば親側の因子を $p$、3 つの子の因子を左から $a,b,c$ とする。左からの積は $[p,pa,pab,pabc]$、右からの積は $[1,c,bc,abc]$。右側の全積を `dropLast()` で落として反転すると、`zip(left, right)` で次の組が得られる。

| 除く因子 | 左の積 | 右の積 | 子へ渡す積 |
|---|---|---|---|
| $a$ | $p$ | $bc$ | $pbc$ |
| $b$ | $pa$ | $c$ | $pac$ |
| $c$ | $pab$ | $1$ | $pab$ |

左右の積を掛けた列 `excludingChild` と子の列 `children[u]` を `zip` すれば、それぞれの子 v に渡す `fromParent[v]` が求まる。頂点 u 自身の答えは `toParent[u] * (fromParent[u] + 1)` を M で割った余り。割り算を使わないので M が合成数でもよい。根では `fromParent[0] = 0`、葉では空積が 1 なので、N = 1 でも答えは 1 になる。

```swift
// EDPC V - Subtree
import AcFoundation
import Algorithms

func main() {
  let (n, m): (Int, Int) = stdin()
  let (children, order) = readTree(n)

  var toParent = Array(repeating: 1, count: n)
  func include(_ product: Int, _ child: Int) -> Int {
    product * (toParent[child] + 1) % m
  }
  for u in order.reversed() {
    toParent[u] = children[u].reduce(1, include)
  }

  var fromParent = Array(repeating: 0, count: n)
  for u in order {
    let left = children[u].reductions(fromParent[u] + 1, include)
    let right = children[u].reversed()
      .reductions(1, include)
      .dropLast().reversed()

    // 各子に、親側と他の子からもらった分を掛け合わせて配る
    let excludingChild = zip(left, right).lazy.map { $0 * $1 % m }
    for (v, count) in zip(children[u], excludingChild) {
      fromParent[v] = count
    }
  }
  for (below, above) in zip(toParent, fromParent) {
    print(below * (above + 1) % m)
  }
}

func readTree(_ n: Int) -> (children: [[Int]], order: [Int]) {
  var neighbors = Array(repeating: [Int](), count: n)
  for _ in 1..<n {
    let (u, v) = (Int.stdin - 1, Int.stdin - 1)
    neighbors[u].append(v)
    neighbors[v].append(u)
  }

  var order = [0]
  for i in 0..<n {
    let u = order[i]
    for v in neighbors[u] { neighbors[v].removeAll { $0 == u } }
    order += neighbors[u]
  }
  return (neighbors, order)
}

main()
```

[V の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_v) ・ [一覧](#一覧) ・ [次へ　W - Intervals](#dp-w)

<a id="dp-w"></a>

## [W - Intervals](https://atcoder.jp/contests/dp/tasks/dp_w?lang=ja)

長さ N の 0 と 1 の列を作る。指定された区間内に 1 があればその区間の重みを得る。負の重みもある中で、合計点を最大にしたい。

先頭 r 文字を決めたとき、最後に 1 を置いた位置を j とする。まだ 1 がなければ j = 0。状態 `(r, j)` の値は、右端が r 以下の区間から得られる得点の最大値。遅延セグメント木の位置 j にこの値を持つ。

r 文字目に 0 を置くと j は変わらない。1 を置くと、どの状態からでも j = r に移れる。そこで、`reduce` の累積値 `previousBest`、つまり直前の全状態の最大値を位置 r に書き込む。

右端が r の区間 `[l, r]` に 1 がある条件は `l ≤ j ≤ r`。`grouped(by: \.right)` で右端ごとに区間をまとめ、`endingAt[r]` の各区間について、半開区間 `interval.left ..< r + 1` に `interval.weight` を加える。全て加えた後の `tree.all_prod()` が次の累積値になる。位置ごとの値は木に残るので、`reduce` からは N 文字を決めた時点の最大値だけ受け取ればよい。

```swift
// EDPC W - Intervals
import AcFoundation
import Algorithms
@preconcurrency import AtCoder

enum RangeMax: LazySegTreeOperation {
  typealias S = Int
  typealias F = Int
  static let op: Op = max
  static let e: S = Int.min
  static let mapping: Mapping = { f, x in x == Int.min ? x : x + f }
  static let composition: Composition = (+)
  static let id: F = 0
}

func main() {
  let (n, m): (Int, Int) = stdin()
  let intervals = (0..<m).map { _ in
    (left: Int.stdin, right: Int.stdin, weight: Int.stdin)
  }
  let endingAt = intervals.grouped(by: \.right)
  var tree = LazySegTree<RangeMax>(n + 1)
  tree.set(0, 0)
  let answer = (1...n).reduce(0) { previousBest, r in
    // r に 1 を置く状態は、直前の全状態から最高点をもらう
    tree.set(r, previousBest)

    for interval in endingAt[r] ?? [] {
      tree.apply(interval.left, r + 1, interval.weight)
    }
    return tree.all_prod()
  }
  print(answer)
}

main()
```

[W の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_w) ・ [一覧](#一覧) ・ [次へ　X - Tower](#dp-x)

<a id="dp-x"></a>

## [X - Tower](https://atcoder.jp/contests/dp/tasks/dp_x?lang=ja)

ブロックを選んで一列に積み、価値の合計を最大にする。各ブロックの上に載せられる総重量は、そのブロックの強度まで。

重さ w、強度 s のブロックから上の総重量は、そのブロック自身を含めて w + s 以下でなければならない。隣り合う 2 個で上段の w + s が下段より大きければ、上下を交換できる。交換しても下段から上の総重量は変わらず、その上限は大きくなる。上に移るブロックの負荷は減る。したがって、上から w + s の昇順に並べた最適解がある。

この順に塔の下へブロックを加える。`.lazy.reductions` で作る各行の c 列目は、処理済みのブロックで作れる総重量 c 以下の塔の最大価値。次のブロックを下に置くと、上に載せる塔に使える重さは `capacity = c - block.weight` になる。

`capacity` が 0 以上なら、強度も考慮して `loadLimit = min(capacity, block.strength)` まで載せられる。上の塔の最大価値 `prev[loadLimit]` に `block.value` を足す。この候補を `capacity` が 0 のところから並べた列が `stacked` だ。[D のもらう DP](#knapsack-pull) と同じく、`chain` で重さの分だけ右にずらして `take` を作り、`zip(skip, take).map(max)` で各列の大きい方を選ぶ。

各ブロック `bottom` を一番下に置く場合を考える。**処理する直前の行** `above` から `above[bottom.strength]` を読めば、その上に載せられる塔の最大価値が分かる。あとは `bottom.value` を足して、底の候補全体で最大値を取ればよい。

`blocks.dropLast()` の N − 1 個を `reductions` に渡すと、初期行を含めて N 行になる。`zip(rows, blocks)` でそれぞれを対応するブロックと組にする。最後のブロックを使った後の行は作らずに済む。

例えば重さ 2、強度 1、価値 4 のブロックと、重さ 5、強度 2、価値 7 のブロックを考える。後者と組になるのは、前者だけで作った行 `[0, 0, 4]`。強度 2 の位置を読めば、2 個積んだ価値は `4 + 7 = 11` と分かる。

別のブロックの上に載せる塔の重量は最大強度 S 以下なので、表の列は S までで足りる。総重量が S を超える塔も、最後に底を選ぶときの候補には含まれる。

```swift
// EDPC X - Tower
import AcFoundation
import Algorithms

func main() {
  let n = Int.stdin
  let blocks = (0..<n).map { _ in
    (weight: Int.stdin, strength: Int.stdin, value: Int.stdin)
  }.sorted { $0.weight + $0.strength < $1.weight + $1.strength }
  let limit = blocks.map(\.strength).max()!
  let empty = Array(repeating: 0, count: limit + 1)
  let rows = blocks.dropLast().lazy.reductions(empty) { prev, block in
    let stacked = prev.indices.lazy.map { capacity in
      let loadLimit = min(capacity, block.strength)
      return prev[loadLimit] + block.value
    }
    let padding = repeatElement(Int.min, count: block.weight)
    let skip = prev
    let take = chain(padding, stacked)

    // 重量の上限ごとに 2 通りの価値をもらい、大きい方を選ぶ
    return zip(skip, take).map(max)
  }
  let scores = zip(rows, blocks).lazy.map { above, bottom in
    above[bottom.strength] + bottom.value
  }
  print(scores.max()!)
}

main()
```

[X の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_x) ・ [一覧](#一覧) ・ [次へ　Y - Grid 2](#dp-y)

<a id="dp-y"></a>

## [Y - Grid 2](https://atcoder.jp/contests/dp/tasks/dp_y?lang=ja)

H と同じく、左上から右か下に進んで右下に至る経路を数え、10⁹ + 7 で割った余りを求める。今度は縦横が最大 10⁵、壁は 3,000 個まで。

壁を座標の辞書順に並べ、最後に終点を加える。この列の点 i を状態とし、`dp[i]` を「点 i に着くまでに、点 i 自身を除いて壁を通らない経路数」とする。点 i が壁なら、そこで初めて壁に当たる経路を数えている。

まず壁を無視して、始点から今の点までの経路数 `paths(from: (1, 1), to: point)` を求める。次に、最初に当たる壁ごとに経路を引く。壁 `wall` まで他の壁を通らずに来る方法が `firstHits` 通りなら、引くのは `firstHits * paths(from: wall, to: point)` 通り。`wall` の先で別の壁に当たっても、最初の壁は 1 つに決まるので二重に引くことはない。

下に r 回、右に c 回進む経路数は $\binom{r+c}{r}$。`reductions` で階乗 `fact` と逆階乗 `invFact` を並べておけば、点間の経路数を定数時間で計算できる。

逆階乗は 1 から順に各整数の逆元を掛けて作る。法 $m=10^9+7$ は素数で、求める範囲は $1 \le i \le H+W-2 < m$。$i \ge 2$ のとき、$m=qi+r$ とおくと $0<r<i$ で、$qi \equiv -r \pmod m$。両辺に $i$ と $r$ の逆元を掛けて整理すると、

$$
i^{-1} \equiv -q\,r^{-1} \pmod m
$$

となる。`reduce(into:)` で小さい順に逆元を並べれば、`m % i` の逆元はすでに求まっている。`inverse[0]` は添字を合わせるための値なので、`dropFirst()` で外してから累積積を取る。

点を 1 個ずつ処理する方も `reduce(into:)` を使う。`zip(points, dp)` は計算済みの経路数 `dp` の末尾で止まるので、今の点より前の壁だけを調べられる。辞書順により `wall.row <= point.row` は保証されるから、壁から今の点に進める条件は `wall.col <= point.col` だけでよい。壁 N 個の後に終点を加えたので、答えは `dp[n]` になる。

```swift
// EDPC Y - Grid 2
import AcFoundation
import Algorithms

func main() {
  let (h, w, n): (Int, Int, Int) = stdin()
  typealias Point = (row: Int, col: Int)
  var points: [Point] = (0..<n).map { _ in (Int.stdin, Int.stdin) }
  points.sort { $0 < $1 }
  points.append((h, w))
  let m = 1_000_000_007
  let last = h + w - 2
  let fact = (1...last).reductions(1) { $0 * $1 % m }

  let inverse = fact.indices.dropFirst(2)
    .reduce(into: [0, 1]) { inv, i in
      inv.append(m - m / i * inv[m % i] % m)
    }
  let invFact = inverse.dropFirst().reductions(1) { $0 * $1 % m }
  func paths(from start: Point, to end: Point) -> Int {
    let down = end.row - start.row
    let right = end.col - start.col
    return fact[down + right] * invFact[down] % m * invFact[right] % m
  }

  let dp = points.reduce(into: [Int]()) { dp, point in
    var ways = paths(from: (1, 1), to: point)
    for (wall, firstHits) in zip(points, dp) where wall.col <= point.col {
      // 最初に当たる壁ごとに経路数をもらい、今の点まで延ばした分を引く
      let blocked = firstHits * paths(from: wall, to: point) % m
      ways = (ways - blocked + m) % m
    }

    dp.append(ways)
  }
  print(dp[n])
}

main()
```

[Y の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_y) ・ [一覧](#一覧) ・ [次へ　Z - Frog 3](#dp-z)

<a id="dp-z"></a>

## [Z - Frog 3](https://atcoder.jp/contests/dp/tasks/dp_z?lang=ja)

A・B のカエルが何個先にでも跳べるようになった。高さは左から順に増え、1 回の遷移費用は高低差の 2 乗に定数 C を足したものになる。

足場 i までの最小費用を $dp[i]$ とし、$dp[0]=0$ とする。最後のジャンプの出発点 j について最小値を取る。二乗を展開し、j によらない項を外に出すと、

$$
\begin{aligned}
dp[i] &= \min_{0\le j<i}\bigl(dp[j]+(h_i-h_j)^2+C\bigr)\\
      &= h_i^2+C+\min_{0\le j<i}\bigl((-2h_j)h_i+dp[j]+h_j^2\bigr).
\end{aligned}
$$

各 j から傾き `slope` が $-2h_j$、切片 `intercept` が $dp[j]+h_j^2$ の直線を作れば、残る計算は $x=h_i$ での直線群の最小値になる。ここで Convex Hull Trick（CHT）を使う。

`adjacentPairs()` が直前と現在の高さ `(h, x)` を、`reduce` の累積値 `previousCost` が直前の最小費用を渡す。`add` で直前の足場の直線を `hull` に加え、`minimum(at: x)` でそれまでの候補の最小値を求める。過去の足場の情報は直線群に残るので、費用の列を別に持つ必要はない。

直線を追加するたびに傾きは減少し、問い合わせる x は増加する。そこで `hull` の両端も `adjacentPairs()` で 2 本ずつ見る。

- 追加時は `.last` で末尾の 2 本 p、q を読み、`isRedundant(q, between: p, and: line)` で q が不要かを調べる。p と q の交点の x 座標が、q と新しい直線の交点の x 座標以上なら、q を除く。交点の順序を比べる積には `Int128` を使う。
- 問い合わせ時は `.first` で先頭の 2 本を読む。2 本目の値が 1 本目以下なら、今後も 2 本目の方が大きくなることはないので、1 本目を除く。

`ArraySlice` なら `removeFirst()` で先頭を定数時間で取り除ける。各直線の追加と除去は高々 1 回ずつなので、全体で O(N)。

```swift
// EDPC Z - Frog 3
import AcFoundation
import Algorithms

func main() {
  let (n, c): (Int, Int) = stdin()
  let heights = [Int].stdin(columns: n)
  typealias Line = (slope: Int, intercept: Int)
  func isRedundant(_ q: Line, between p: Line, and r: Line) -> Bool {
    Int128(q.intercept - p.intercept) * Int128(q.slope - r.slope)
      >= Int128(r.intercept - q.intercept) * Int128(p.slope - q.slope)
  }

  var hull = ArraySlice<Line>()
  func add(_ line: Line) {
    while let (p, q) = hull.adjacentPairs().last,
      isRedundant(q, between: p, and: line)
    {
      hull.removeLast()
    }
    hull.append(line)
  }

  func minimum(at x: Int) -> Int {
    func value(_ line: Line) -> Int { line.slope * x + line.intercept }
    while let (p, q) = hull.adjacentPairs().first,
      value(q) <= value(p)
    {
      hull.removeFirst()
    }
    return value(hull.first!)
  }

  let answer = heights.adjacentPairs().reduce(0) { previousCost, pair in
    let (h, x) = pair
    add((slope: -2 * h, intercept: previousCost + h * h))

    // これまでの足場から直線の最小値をもらい、着地点の項を足す
    return minimum(at: x) + x * x + c
  }
  print(answer)
}

main()
```

[Z の提出画面](https://atcoder.jp/contests/dp/submit?taskScreenName=dp_z) ・ [一覧](#一覧) ・ [まとめ](#patterns) ・ [動作確認](#動作確認)

## 一覧

全 32 実装のうち、`reduce` 系だけを使うものが **18**、`reductions` だけを使うものが **3**、両方を使うものが **11**。G の層ごとの計算で使う入次数や J の皿の枚数など、前処理での使用も含めている。

表の `reduce` 欄には最後に受け取る値、`reductions` 欄には各段階から取り出す値を示した。`into:` は配列や表を直接更新する形、`lazy` は結果を順に消費する形を表す。

| 問題 | 解法 | `reduce` | `reductions` | 時間 | 作業領域 | 入力例 |
|---|---|---|---|---|---|---:|
| [A - Frog 1](#dp-a) | [もらう DP](#frog-pull) | 直近 2 組の高さと費用 | — | O(N) | O(1) | 3 |
| [A - Frog 1](#dp-a) | [配る DP](#frog-push) | `into:` 各足場までの最小費用の表 | — | O(N) | O(N) | 3 |
| [B - Frog 2](#dp-b) | [もらう DP](#frog2-pull) | 直近 K 組の高さと費用 | — | O(NK) | O(K) | 4 |
| [B - Frog 2](#dp-b) | [配る DP](#frog2-push) | `into:` 各足場までの最小費用の表 | — | O(NK) | O(N) | 4 |
| [C - Vacation](#dp-c) | 活動別の DP | 最終日の活動別の最大値 | — | O(N) | O(1) | 3 |
| [D - Knapsack 1](#dp-d) | [もらう DP](#knapsack-pull) | 容量ごとの最大価値 | — | O(NW) | O(W) | 3 |
| [D - Knapsack 1](#dp-d) | [配る DP](#knapsack-push) | `into:` 容量ごとの最大価値 | — | O(NW) | O(W) | 3 |
| [E - Knapsack 2](#dp-e) | 0-1 ナップサック | 価値ごとの最小重量 | — | O(NV) | O(V) | 3 |
| [F - LCS](#dp-f) | 最長共通部分列 | — | 各列の値と復元用の各行 | O(NM) | O(NM) | 4 |
| [G - Longest Path](#dp-g) | [もらう DP](#longest-pull) | `into:` 各頂点からの最長路の長さ | — | O(N + M) | O(N + M) | 3 |
| [G - Longest Path](#dp-g) | [配る DP](#longest-push) | `into:` 各頂点までの最長路の長さ | — | O(N + M) | O(N + M) | 3 |
| [G - Longest Path](#dp-g) | [層ごとの計算](#longest-layers) | `into:` 各頂点の入次数 | 層ごとの頂点集合 | 期待 O(N + M) | O(N + M) | 3 |
| [H - Grid 1](#dp-h) | 経路の数え上げ | 最終行 | 各マスの経路数 | O(HW) | O(W) | 4 |
| [I - Coins](#dp-i) | 確率 DP | 表の枚数の分布と過半数の確率 | — | O(N²) | O(N) | 3 |
| [J - Sushi](#dp-j) | 期待値 DP | `into:` 寿司の個数別の皿の枚数 | 皿数 i ごとの期待値 | O(N³) | O(N²) | 4 |
| [K - Stones](#dp-k) | ゲームの勝敗 | `into:` 勝敗表 | — | O(NK) | O(K) | 6 |
| [L - Deque](#dp-l) | 区間 DP | 右端を N−1 に固定した行 | 左端ごとの得点差 | O(N²) | O(N) | 5 |
| [M - Candies](#dp-m) | 区間和 | 全員に配った後の行 | 飴の個数ごとの配り方 | O(N(K + 1)) | O(K + 1) | 4 |
| [N - Slimes](#dp-n) | 区間 DP | 分割の最小費用、`into:` 全区間の表 | 大きさの累積和 | O(N³) | O(N²) | 4 |
| [O - Matching](#dp-o) | 部分集合 DP | 相性のマスク、`into:` 集合ごとのマッチング数 | — | O(N·2ᴺ) | O(2ᴺ) | 4 |
| [P - Independent Set](#dp-p) | 木 DP | 子をまとめた白・黒の通り数 | — | O(N) | O(N) | 4 |
| [Q - Flowers](#dp-q) | 分割統治 | — | `lazy` 高さ順に見た左半分の累積最大値 | O(N log N) | O(N) | 4 |
| [Q - Flowers](#セグメント木を使う場合) | セグメント木 | 美しさの総和の最大値 | — | O(N log N) | O(N) | 4 |
| [R - Walk](#dp-r) | 繰り返し二乗法 | K 歩後の終点別の個数と総数 | `lazy` 隣接行列の累乗 | O(N³ log(K + 1)) | O(N²) | 5 |
| [S - Digit Sum](#dp-s) | 桁 DP | 全桁を読んだ後の `(lessCounts, equalRemainder)` | 余り別個数の累積和 | O(L(D + 10)) | O(D + 10) | 3 |
| [T - Permutation](#dp-t) | 順位による DP | 最終行とその総和 | 順位別個数の累積和 | O(N²) | O(N) | 3 |
| [U - Grouping](#dp-u) | 部分集合 DP | 1 組にしたときの得点、`into:` 分割の最大得点 | — | O(3ᴺ) | O(2ᴺ) | 4 |
| [V - Subtree](#dp-v) | 全方位木 DP | 子から親への寄与 | 左右からの累積積 | O(N) | O(N) | 4 |
| [W - Intervals](#dp-w) | 遅延セグメント木 | N 文字を決めた後の最大値 | — | 期待 O((N + M) log(N + 1)) | O(N + M) | 5 |
| [X - Tower](#dp-x) | ナップサック DP | — | `lazy` 各ブロックを加える直前の行 | O(N log N + NS) | O(N + S) | 4 |
| [Y - Grid 2](#dp-y) | 経路の数え上げ | `into:` 逆元の表と各点までの経路数 | 階乗と逆階乗 | O(H + W + N²) | O(H + W + N) | 4 |
| [Z - Frog 3](#dp-z) | Convex Hull Trick | 最後の足場までの最小費用 | — | O(N) | O(N) | 3 |

時間は解法全体、作業領域は入力配列を除いたもの。X は並べ替え用の領域も含む。各問の解法は [kyopro_friends の全問解説](https://kyopro-friends.hatenablog.com/entry/2019/01/12/230754) と [hamayanhamayan の解法一覧](https://blog.hamayanhamayan.com/entry/2019/01/12/163853) を参照した。

### 途中の値をどこまで残すか

- **同じ 1 行でも、内側と外側で使い分ける。** H・L・M では、内側の `reductions` が 1 行を作り、外側の `reduce` がその行を引き継ぐ。F では復元に過去の行も使うため、外側も `reductions` になる。
- **表全体を 1 個の累積値にできる。** N・Y は計算済みの表に値を追加する。`reduce(into:)` なら完成した表を受け取れる。`reductions(into:)` の即時評価版で更新のたびに表を残すと、配列のコピーが増える。
- **更新直前の値も取り出せる。** Q の分割統治と X では、`.lazy.reductions` が初期値から始まることを利用する。入力と `zip` すると、各要素を処理する直前の累積値がその要素と組になる。
- **同じ計算でも、必要な値が変わる。** V で子から親へ渡す積は `reduce`、親から子へ渡すために子を 1 個ずつ除いた積は左右からの `reductions` で求める。掛け算をする関数 `include` は共通だ。

<a id="patterns"></a>

## まとめ　Swift で書く DP の 5 つの定型

以下は擬似コード。

### ① もらう DP（A・B・C）

```swift
let last = inputs.reduce(start) { prev, input in
  func via(_ from: State) -> Int {
    // 遷移費用
  }

  let cost = prev.lazy.map(via).min()!

  return ...
}
```

遷移元が固定数なら、A のように `min(via(...), via(...))` と書ける。

### ② 配る DP（A・B・D・G）

```swift
let dp = order.reduce(into: start) { dp, from in
  for to in destinations(from) {
    let cost = dp[from] + weight(from, to)

    dp[to] = min(dp[to], cost)
  }
}
```

### ③ 選択肢ごとに行を作る DP（D・E・X）

```swift
let last = items.reduce(start) { prev, item in
  let skip = ...
  let take = ...

  return zip(skip, take).map(max)
}
```

これは特に Swift らしいと思う。

### ④ 同じ行の直前の値も使う DP（F・H・L・M）

```swift
let last = rows.reduce(start) { prev, row in
  zip(prev, row).reductions(0) { left, pair in
    let (up, cell) = pair

    return ...
  }
}
```

外側の `reduce` で行を進め、内側の `reductions` で行を作る。

### ⑤ 過去の任意の状態を参照する DP（K・N・O・U・Y）

```swift
let dp = order.reduce(into: start) { dp, state in
  let value = ...

  dp.append(value)
}
```

---

そして、これらとは独立して、**累積値をどう扱うか**という選択がある。

| 必要なもの      | Swift             |
| ---------- | ----------------- |
| 最終状態       | `reduce`          |
| 直接更新する表    | `reduce(into:)`   |
| 初期状態を含む全履歴 | `reductions`      |
| 途中の状態を順次利用 | `lazy.reductions` |

面白いのは、**もらう・配るという遷移の方向と、`reduce`・`reductions` という状態の保持方法が、別々の設計軸になっている**ことだと思う。

### 用語の参考

- けんちょん「[Educational DP Contest の A ～ E 問題の解説と類題集](https://qiita.com/drken/items/dc53c683d6de8aeacf5a)」では A で両方向を比較し、B を配る DP で解いている。
- 同「[DP の配列使いまわしテクニックを特集](https://qiita.com/drken/items/68b8503ad4ffb469624c)」では、D のナップサックで 1 行を使い回すときの更新順を両方向で示している。
- 同「[Educational DP Contest の F ～ J 問題の解説と類題集](https://qiita.com/drken/items/03c7db44ccd27820ea0d)」の G では、各頂点からの長さをメモ化再帰で、各頂点までの長さを幅優先探索で求めている。本記事では同じ頂点列を逆順と順方向にたどる。
- [岡本吉央「離散最適化基礎論」第 6 回](https://dopal.cs.uec.ac.jp/okamotoy/lect/2025/exptime/exptimelect06.pdf) のスライド 19〜20 では、状態と状態の値を定めてから再帰式を立てている。
- [田村明久「動的計画」『電子情報通信学会 知識の森』12 群 2 編 6 章 3 節](https://www.ieice-hbkb.org/files/12/12gun_02hen_06.pdf#page=9) では、最適性の原理と 0-1 ナップサック問題への適用を扱っている。

## 動作確認

2026-12-15。Swift 6.4.2、Swift Algorithms 1.2.1、AtCoderKit の Release モジュールを使い、各実装を単独の Swift プログラムとして `swiftc -swift-version 6 -O -warnings-as-errors` でビルドした。

- 全 26 問の公式入力例 100 件で確認。A・B・D・Q は各 2 実装、G は 3 実装で実行し、合計 120 回の照合で全て判定条件を満たした。
- F は出力の長さが解答例と等しく、両方の文字列の部分列であることを確認した。I・J は絶対誤差または相対誤差 10⁻⁹ 以内、他は前後の空白を除いて比較した。
- 全 32 実装で主な入力サイズを制約上限にした自作入力も検査した。例えば O は N = 21 で全組が適合する場合の 21!、Q は N = 200,000 で高さが昇順の場合の総和、V は 100,000 頂点の一本道で各頂点を含む区間数と照合した。O・V では指定の法で割った余りを使った。
- A は 248 件、B・G は各 128 件の小さな入力で経路を、D・E は共通の 256 件で品物の選び方を全列挙し、各実装の答えと照合した。Q の分割統治・U・V・X は小さな入力を各 150 件用意し、それぞれ部分列、集合の分割、連結な頂点集合、ブロックの並べ方を全列挙した結果とも照合した。

Swift 6.2 でも、使用するライブラリの該当ソースとモジュールを使って全 32 実装をローカルでビルドし、同じ入力例と上限サイズのテストを確認した。AtCoder には提出していない。
