# reductions

Instance Method

## reductions(\_:)

シーケンスの要素を順に組み合わせ、各段階の累積結果を配列で返します。

[Swift Algorithms 1.2.1](https://github.com/apple/swift-algorithms/blob/1.2.1/Sources/Algorithms/Reductions.swift#L418) ｜ `Sequence`

```swift
func reductions(
  _ transform: (Self.Element, Self.Element) throws -> Self.Element
) rethrows -> [Self.Element]
```

### 引数

**`transform`**

直前の累積結果と次の要素を受け取り、新しい累積結果を返すクロージャ。

### 戻り値

先頭要素に続いて、`transform` の戻り値を順に並べた配列。シーケンスが空の場合は空配列を返します。

### 解説

```swift
import Algorithms

let a = [3, 1, 4, 1, 5, 9]
print(a.reductions(+))  // [3, 4, 8, 9, 14, 23]
```

先頭の `3` はそのまま結果に入ります。次に `3 + 1` で `4`、その次に `4 + 4` で `8` が得られます。要素が 1 個以下の場合、`transform` は呼び出されません。

**計算量**　要素数を n として O(n)。`transform` の実行と各結果の保存にかかる時間を O(1) とします。

## バリエーション

| 即時評価（`Sequence`） | 遅延評価（`LazySequenceProtocol`） | 順に得られる値 |
|---|---|---|
| `a.reductions(+)` | `a.lazy.reductions(+)` | `[3, 4, 8, 9, 14, 23]` |
| `a.reductions(0, +)` | `a.lazy.reductions(0, +)` | `[0, 3, 4, 8, 9, 14, 23]` |
| `a.reductions(into: 0, +=)` | `a.lazy.reductions(into: 0, +=)` | `[0, 3, 4, 8, 9, 14, 23]` |

初期値を省くと、先頭要素から始まる n 個の値が得られます。初期値を渡すと、その値を含めて n + 1 個になります。空のシーケンスでも初期値が 1 個残ります。

初期値には要素と異なる型も使えます。`into:` ではクロージャの第 1 引数を `inout` で受け取り、累積値を直接更新します。

即時評価版は、すべての累積値を配列に保存します。`.lazy` を付けると、列挙しながら累積値を計算するシーケンスを O(1) で作れます。

```swift
let totals = a.lazy.reductions(0, +)
print(Array(totals.prefix(4)))  // [0, 3, 4, 8]
```

即時評価版ではエラーを投げるクロージャも使えます。遅延評価版のクロージャは `@escaping` で、エラーを投げられません。

> `into:` でも、即時評価版は途中の結果をすべて保存します。例えば、配列に 1 要素ずつ追加していくと、コピーによって時間と領域がともに O(n²) になることがあります。

---

## 競技プログラミングでの使用例

各問の入力例 1 を使って、解法のうち `reductions` が登場する部分を紹介します。

| 分野 | 使用例 |
|---|---|
| 基本操作 | [累積和](#累積和) ・ [窓口の待ち行列](#窓口の待ち行列) ・ [隣り合う文字](#隣り合う文字) ・ [最小値の更新](#最小値の更新) ・ [貪欲法](#貪欲法) |
| 数列 | [累積 XOR](#累積-xor) ・ [数列の復元](#数列の復元) ・ [累積最大値](#累積最大値) ・ [累積最小値と二分探索](#累積最小値と二分探索) ・ [しゃくとり法](#しゃくとり法) ・ [隣接交換と区間和](#隣接交換と区間和) ・ [ピラミッド](#ピラミッド) |
| 座標とグリッド | [風による移動](#風による移動) ・ [2 次元累積和](#2-次元累積和) ・ [3 次元累積和](#3-次元累積和) ・ [2 次元累積最大値](#2-次元累積最大値) |
| 桁と区間の計算 | [部分文字列の総和](#部分文字列の総和) ・ [ダブリング](#ダブリング) ・ [二階差分](#二階差分) |
| 動的計画法 | [直前 2 項からの遷移](#直前-2-項からの遷移) ・ [直前 K 項からの遷移](#直前-k-項からの遷移) ・ [順列 DP](#順列-dp) ・ [ワーシャルフロイド法](#ワーシャルフロイド法) ・ [全方位木 DP](#全方位木-dp) ・ [行列の区間積](#行列の区間積) |

### 累積和

[ABC305 B · ABCDEFG](https://atcoder.jp/contests/abc305/tasks/abc305_b?lang=ja)

直線上に A から G までの 7 点が並んでいます。隣り合う点の距離が、冒頭の `[3, 1, 4, 1, 5, 9]` です。

| 地点 | A | B | C | D | E | F | G |
|---|---:|---:|---:|---:|---:|---:|---:|
| `a.reductions(+)` | | 3 | 4 | 8 | 9 | 14 | 23 |
| `a.reductions(0, +)` | 0 | 3 | 4 | 8 | 9 | 14 | 23 |

距離は 6 個、座標は 7 個。先頭の `0` が A の座標です。

```swift
let positions = a.reductions(0, +)
let x = Dictionary(uniqueKeysWithValues: zip("ABCDEFG", positions))
print(abs(x["A"]! - x["C"]!))  // 4
```

`s = a.reductions(0, +)` とすると、`s[i]` は先頭 i 個の和です。`a[l..<r]` の和は `s[r] - s[l]`、1 始まりの閉区間 `L...R` の和は `s[R] - s[L - 1]` です。

### 窓口の待ち行列

[ABC358 B · Ticket Counter](https://atcoder.jp/contests/abc358/tasks/abc358_b?lang=ja)

窓口は 1 つ。1 人に 4 秒かかります。到着時刻を順に渡すと、手続きの終了時刻が並びます。

```swift
let arrivals = [0, 2, 10]
let serviceTime = 4
let finishTimes = arrivals.reductions(0) { available, arrival in
  max(available, arrival) + serviceTime
}
print(Array(finishTimes.dropFirst()))  // [4, 8, 14]
```

2 人目は到着してから 2 秒待ち、3 人目はすぐに手続きを始めます。先頭の `0` は窓口が開く時刻なので、`dropFirst()` で外します。

### 隣り合う文字

[ABC328 C · Consecutive](https://atcoder.jp/contests/abc328/tasks/abc328_c?lang=ja)

`mississippi` のうち、指定された範囲で同じ文字が隣り合う箇所を数えます。

```swift
let same = "mississippi".adjacentPairs().reductions(0) { count, pair in
  let (left, right) = pair
  return left == right ? count + 1 : count
}
print(same)  // [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3]

let (start, end) = (3, 9)
print(same[end - 1] - same[start - 1])  // 2
```

11 文字から `adjacentPairs()` で 10 組を作り、`reductions(0)` で 11 個の累積値に戻します。3 文字目から 9 文字目の `ssissip` には `ss` が 2 組あります。

### 最小値の更新

[ABC448 A · chmin](https://atcoder.jp/contests/abc448/tasks/abc448_a?lang=ja)

初期値は `10` です。最小値を更新したら `1`、それ以外は `0` を出力します。

```swift
let lows = [6, 4, 7, 1, 3].reductions(10, min)
print(lows)  // [10, 6, 4, 4, 1, 1]

let changed = lows.adjacentPairs().map { before, after in
  after < before ? 1 : 0
}
print(changed)  // [1, 1, 0, 1, 0]
```

`reductions` で 5 個の値から 6 個の状態を作り、`adjacentPairs()` で更新前と更新後の 5 組を取り出します。

### 貪欲法

[ABC048 C · Boxes and Candies](https://atcoder.jp/contests/abc048/tasks/arc064_a)

隣り合う 2 箱の合計が 3 個以下になるように、できるだけ多くのあめを残します。左の箱に 2 個残したら、今の箱には 1 個まで残せます。

```swift
let boxes = [2, 2, 2]
let limit = 3
let kept = boxes.reductions(0) { left, count in
  min(count, limit - left)
}
print(Array(kept.dropFirst()))  // [2, 1, 2]
```

`left` は左の箱に**残した個数**です。今の箱で余分に 1 個減らしても、次の箱で増やせるのは高々 1 個です。そこで左から順に、残せるだけ残します。

### 累積 XOR

[ABC035 C · オセロ](https://atcoder.jp/contests/abc035/tasks/abc035_c?lang=ja)

黒い駒が 5 個並んでいます。区間を裏返すたびに、左端と右端の一つ先に印を付けます。同じ位置に 2 回付いた印は XOR で消えます。

```swift
let n = 5
var flips = Array(repeating: 0, count: n + 1)
for (left, right) in [(1, 4), (2, 5), (3, 3), (1, 5)] {
  flips[left - 1] ^= 1
  flips[right] ^= 1
}
print(flips)                          // [0, 1, 1, 1, 1, 0]
print(flips.prefix(n).reductions(^))  // [0, 1, 0, 1, 0]
```

印を通るたびに黒（0）と白（1）が切り替わります。`flips[0]` がそのまま 1 枚目の色になるので、初期値を省くと駒の数だけ結果が並びます。

### 数列の復元

[ABC467 C · Adjacent Sums (easy)](https://atcoder.jp/contests/abc467/tasks/abc467_c?lang=ja)

`[1, 1, 1]` の中から 1 個選び、1 を足す操作を繰り返します。目標は、隣り合う 2 数の和を 2 で割った余りを `[1, 1]` にすることです。

各要素の偶奇を 0 と 1 で表すと、隣り合う 2 数の和の偶奇は XOR で求まります。`x ^ y = b` なら `y = x ^ b`。先頭の偶奇を決めると、残りも決まります。

```swift
let pairParity = [1, 1]
print(pairParity.reductions(0, ^))  // [0, 1, 0]
print(pairParity.reductions(1, ^))  // [1, 0, 1]
```

元の列と偶奇が違うのは、最初の候補では 2 か所、次の候補では 1 か所です。真ん中だけに 1 を足して `[1, 2, 1]` にすれば、1 回で済みます。

```swift
let parities = [1, 0, 1]
let pairs = parities.adjacentPairs().map(^)
print(pairs)                             // [1, 1]
print(pairs.reductions(parities[0], ^))  // [1, 0, 1]
```

`adjacentPairs().map(^)` で 1 個短くなった列が、先頭の値を渡した `reductions` で元に戻ります。

### 累積最大値

[ABC396 C · Buy Balls](https://atcoder.jp/contests/abc396/tasks/abc396_c?lang=ja)

黒いボールを k 個選ぶと、白いボールを k 個まで選べます。価値が負のボールもあるので、選べるだけ選ぶと損をすることがあります。

```swift
let white = [3, -2, -4].sorted(by: >)
let exact = white.reductions(0, +)  // [0, 3, 1, -3]
let atMost = exact.reductions(max)  // [0, 3, 3,  3]
```

`exact[k]` は **ちょうど k 個**、`atMost[k]` は **k 個まで** 選んだときの最大値です。0 個のときの値はすでに `exact[0]` にあります。

```swift
let black = [8, 5, -1, 3].sorted(by: >)
let scores = black.reductions(0, +).enumerated().map { k, blackValue in
  blackValue + atMost[min(k, white.count)]
}
print(scores)         // [0, 11, 16, 19, 18]
print(scores.max()!)  // 19
```

### 累積最小値と二分探索

[ABC382 C · Kaiten Sushi](https://atcoder.jp/contests/abc382/tasks/abc382_c?lang=ja)

寿司は客の前を順に流れます。おいしさが自分の基準以上なら、その人が寿司を取ります。基準が順に `[3, 8, 2]` なら、2 人目が取れる寿司はすべて 1 人目が取ってしまいます。

```swift
let thresholds = [3, 8, 2].reductions(min)  // [3, 3, 2]
let customers = [5, 2, 1].map { taste in
  let first = thresholds.partitioningIndex { $0 <= taste }
  return first == thresholds.endIndex ? -1 : first + 1
}
print(customers)  // [1, 3, -1]
```

累積最小値は単調非増加で、初めて値が `taste` 以下になる位置は元の列と一致します。人の順番を保ったまま、寿司 1 皿につき O(log n) で探せます。

### しゃくとり法

[鉄則 A13 · Close Pairs](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_m?lang=ja)

昇順に並んだ 7 個の値から、差が 10 以下になる 2 個の組を数えます。左端を 1 つ進めても、条件を満たす右端の範囲は縮みません。そこで、前の左端で止まった右端を初期値として受け取り、そこから先だけを調べます。

```swift
let positions = [11, 12, 16, 22, 27, 28, 31]
let k = 10
let ends = positions.indices.lazy.reductions(positions.startIndex) { end, left in
  (max(end, left + 1)..<positions.endIndex).first { positions[$0] - positions[left] > k }
    ?? positions.endIndex
}
print(Array(ends.dropFirst()))  // [3, 4, 4, 7, 7, 7, 7]

let pairs = zip(positions.indices, ends.dropFirst()).reduce(0) { total, range in
  let (left, end) = range
  return total + end - left - 1
}
print(pairs)  // 11
```

`end` は条件を初めて満たさなくなる位置で、左端 `left` と組めるのは `left + 1..<end` です。累積値が値ではなく位置なので、初期値は `0` ではなく `startIndex` と書きます。先頭の初期値は `dropFirst()` で外します。

右端は戻らないので、`first` が調べる位置は全体で O(n) 個です。`.lazy` を付けると右端を配列に保存せず、`zip` と `reduce` で順に消費するので、追加領域は O(1) です。

### 隣接交換と区間和

[ABC442 D · Swap and Range Sum](https://atcoder.jp/contests/abc442/tasks/abc442_d?lang=ja)

`[2, 7, 1, 8]` の `7` と `1` を入れ替えると、累積和のうち変わるのは 2 個目までの和だけです。

```swift
var sums = [2, 7, 1, 8].reductions(0, +)  // [0, 2, 9, 10, 18]
let i = 2  // 左から 2 番目と 3 番目を交換
let right = sums[i + 1] - sums[i]
sums[i] = sums[i - 1] + right
print(sums)  // [0, 2, 3, 10, 18]
```

`right` は `10 - 9 = 1`、交換後の `sums[2]` は `2 + 1 = 3`。隣接交換も区間和の取得も 1 回 O(1) で済みます。

### ピラミッド

[ABC336 D · Pyramid](https://atcoder.jp/contests/abc336/tasks/abc336_d?lang=ja)

左右に 1 ずつ低くなる山をどこまで高くできるか求めます。どちらから登っても、高さは「直前の高さ + 1」と「その位置の元の高さ」の小さい方です。

```swift
let heights = [2, 2, 3, 1, 1]
func climb(_ height: Int, _ limit: Int) -> Int {
  min(height + 1, limit)
}

let fromLeft = heights.reductions(0, climb).dropFirst()
let fromRight = heights.reversed().reductions(0, climb).dropFirst()
let peaks = zip(fromLeft, fromRight.reversed()).map(min)
print(peaks)         // [1, 2, 2, 1, 1]
print(peaks.max()!)  // 2
```

| 位置 | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|
| 左から登れる高さ | 1 | 2 | 3 | 1 | 1 |
| 右から登れる高さ | 2 | 2 | 2 | 1 | 1 |
| 頂点にできる高さ | 1 | 2 | 2 | 1 | 1 |

3 番目は左からなら高さ 3 まで届きます。右隣が 1 なので、両側に斜面を作ると高さは 2 までです。

### 風による移動

[ABC398 D · Bonfire](https://atcoder.jp/contests/abc398/tasks/abc398_d?lang=ja)

原点のたき火から出た煙が風に流されます。`into:` を使うと、風向きに応じて行か列の一方だけを更新できます。

```swift
struct Point: Hashable {
  var row = 0
  var col = 0
}

let path = "NNEEWS".reductions(into: Point()) { position, wind in
  switch wind {
  case "N": position.row -= 1
  case "S": position.row += 1
  case "W": position.col -= 1
  case "E": position.col += 1
  default: break
  }
}
// (0, 0) → (-1, 0) → (-2, 0) → (-2, 1) → (-2, 2) → (-2, 1) → (-1, 1)
```

原点に煙がなくなるたびに、新しい煙が出ます。時刻 s に原点にあった煙は、時刻 t に `path[t] - path[s]` にいます。観測点に煙があるかどうかは、`path[t] - target` を以前に通ったかどうかで分かります。

```swift
let target = Point(row: -2, col: 1)
var seen: Set<Point> = [Point()]
var answer = ""
for current in path.dropFirst() {
  let past = Point(row: current.row - target.row, col: current.col - target.col)
  answer += seen.contains(past) ? "1" : "0"
  seen.insert(current)
}
print(answer)  // 001010
```

### 2 次元累積和

[ABC005 D · おいしいたこ焼きの焼き方](https://atcoder.jp/contests/abc005/tasks/abc005_4?lang=ja)

たこ焼き器の長方形の範囲を選び、おいしさの合計を求めます。初期値にゼロの行を渡すと、累積和の表が 1 行ずつできます。

```swift
func prefix2(_ grid: [[Int]]) -> [[Int]] {
  let zeroRow = Array(repeating: 0, count: (grid.first?.count ?? 0) + 1)
  return grid.reductions(zeroRow) { prev, row in
    zip(prev, row.reductions(0, +)).map(+)
  }
}

let plate = [[3, 2, 1], [2, 2, 1], [1, 1, 1]]
let table = prefix2(plate)
// [[0, 0,  0,  0],
//  [0, 3,  5,  6],
//  [0, 5,  9, 11],
//  [0, 6, 11, 14]]
```

内側の `reductions` で横に足し、外側の `reductions` で縦に足します。例えば 2 行目の累積和 `[0, 2, 4, 5]` を 1 行目の `[0, 3, 5, 6]` に足すと、`[0, 5, 9, 11]` になります。

```swift
func rectangle(_ sums: [[Int]], rows: Range<Int>, columns: Range<Int>) -> Int {
  let top = sums[rows.lowerBound]
  let bottom = sums[rows.upperBound]
  let (left, right) = (columns.lowerBound, columns.upperBound)
  return (bottom[right] - bottom[left]) - (top[right] - top[left])
}

print(rectangle(table, rows: 0..<2, columns: 0..<2))  // 9
```

3 × 3 の盤面には面積 5 の長方形がありません。5 個まで焼ける店員には、左上の 4 個を選んだときの `9` が答えになります。ここでも「ちょうど」から「まで」への変換が使えます。

```swift
// 面積ごとのおいしさの最大値。該当する長方形がなければ 0
let exact = [0, 3, 5, 6, 9, 0, 11, 0, 0, 14]
let atMost = exact.reductions(max)
print(atMost)  // [0, 3, 5, 6, 9, 9, 11, 11, 11, 14]
```

### 3 次元累積和

[ABC366 D · Cuboid Sum Query](https://atcoder.jp/contests/abc366/tasks/abc366_d?lang=ja)

前節の `prefix2` と `rectangle` を使います。初期値を 0 の行から 0 の面に替え、各面の 2 次元累積和を奥行き方向に足します。

```swift
let cube = [
  [[1, 2], [3, 4]],
  [[5, 6], [7, 8]]
]
let side = cube.count + 1
let zeroRow = Array(repeating: 0, count: side)
let zeroPlane = Array(repeating: zeroRow, count: side)
let volume = cube.reductions(zeroPlane) { prev, plane in
  zip(prev, prefix2(plane)).map { zip($0, $1).map(+) }
}
```

`volume[i]` は先頭 i 面を重ねた 2 次元累積和です。2 面目だけを取り出すには、2 面分の和から 1 面分の和を引きます。

```swift
let firstTwo = rectangle(volume[2], rows: 0..<2, columns: 0..<2)
let first = rectangle(volume[1], rows: 0..<2, columns: 0..<2)
print(firstTwo - first)  // 26 (= 5 + 6 + 7 + 8)
```

2 次元でも 3 次元でも、表の作成にかかる時間と領域はマスの総数に比例し、区間の和は O(1) で求まります。

### 2 次元累積最大値

[ABC464 E · Fill-Rect Query](https://atcoder.jp/contests/abc464/tasks/abc464_e?lang=ja)

左上のマスから指定したマスまで、長方形を同じ文字で塗ります。操作のたびに、長方形の右下のマスにだけ操作番号を書き込みます。

| 操作 | 右下の位置（行, 列） | 文字 |
|---:|---|---|
| 1 | (2, 2) | B |
| 2 | (1, 3) | C |
| 3 | (2, 1) | D |

あるマスを塗った操作は、そのマスから右下に広がる長方形の中に記録されています。いちばん大きい番号が、最後に塗った操作です。

```swift
let marks = [[0, 0, 2], [3, 1, 0]]
let fromRight = marks.map { row in
  Array(row.reversed().reductions(max).reversed())
}
let last = fromRight.reversed().reductions { below, row in
  zip(below, row).map(max)
}.reversed()

let letters = Array("ABCD")  // 0 は初期状態の A
let grid = last.map { row in String(row.map { letters[$0] }) }
print(grid)  // ["DCC", "DBA"]
```

| 操作番号 | 右から `max` | 下から `max` |
|---|---|---|
| `0 0 2` | `2 2 2` | `3 2 2` |
| `3 1 0` | `3 1 0` | `3 1 0` |

### 部分文字列の総和

[ABC379 E · Sum of All Substrings](https://atcoder.jp/contests/abc379/tasks/abc379_e?lang=ja)

`379` の連続部分文字列をすべて足すと、`3 + 37 + 379 + 7 + 79 + 9 = 514` です。

一の位に `3` が現れるのは `3` の 1 回。`7` は `7` と `37` の 2 回、`9` は `9`、`79`、`379` の 3 回です。十の位では最後の `9` を、百の位ではさらに `7` を除けば、同じ数え方ができます。

```swift
let digits = [3, 7, 9]
let weighted = zip(1..., digits).map(*)
print(weighted)                // [3, 14, 27]
print(weighted.reductions(+))  // [3, 17, 44]
```

これが繰り上がり前の百、十、一の位です。右から順に繰り上げると `[3, 17, 44] → [3, 21, 4] → [5, 1, 4]`。桁数が増えても、各桁を一度ずつ処理すれば済みます。

### ダブリング

[ABC367 E · Permute K times](https://atcoder.jp/contests/abc367/tasks/abc367_e?lang=ja)

配列の各要素を、指定された位置の値で一斉に置き換えます。1 回後に位置 i が参照するのは `next[i]`、2 回後は `next[next[i]]` です。

```swift
let next = [5, 2, 6, 3, 1, 4, 6].map { $0 - 1 }  // 0 始まり
let powers = (1...).lazy.reductions(next) { jump, _ in
  jump.map { jump[$0] }
}
```

| 操作回数 | 参照先（0 始まり） |
|---:|---|
| 1 | `[4, 1, 5, 2, 0, 3, 5]` |
| 2 | `[0, 1, 3, 5, 4, 2, 3]` |
| 4 | `[0, 1, 5, 2, 4, 3, 5]` |
| 8 | `[0, 1, 3, 5, 4, 2, 3]` |

`jump[i]` の参照先は `jump[jump[i]]`。同じ移動をもう一度たどると、操作回数が 2 倍になります。次の行は直前の行だけで決まるので、`1...` の各要素は `_` で受け流します。

```swift
let k = 3
var values = [1, 2, 3, 5, 7, 9, 11]
let bitCount = Int.bitWidth - k.leadingZeroBitCount
for (bit, jump) in zip(0..<bitCount, powers) where k & (1 << bit) != 0 {
  values = jump.map { values[$0] }
}
print(values)  // [7, 2, 3, 5, 1, 9, 3]
```

3 回なら 1 回と 2 回、13 回なら 1 回と 4 回と 8 回。`zip` でビット位置と行を組にして、k のビットが立っている行だけを使います。0 回なら `bitCount` も 0 で、元の配列が残ります。

配列の長さを n、k のビット数を b とすると、各行の作成に O(n)、全体で O(n × b) かかります。`.lazy` で 1 行ずつ使うので、追加領域は O(n) です。

### 二階差分

[ABC407 F · Sums of Sliding Window Maximum](https://atcoder.jp/contests/abc407/tasks/abc407_f?lang=ja) ・ [解説](https://atcoder.jp/contests/abc407/editorial/13108)

`[5, 3, 4, 2]` に幅 k の窓を滑らせ、窓ごとの最大値の合計をすべての k について求めます。例えば `4` が最大になる窓だけを抜き出すと、次のようになります。

| 窓の幅 | 1 | 2 | 3 | 4 |
|---|---:|---:|---:|---:|
| `4` が最大の窓 | `[4]` | `[3, 4]`、`[4, 2]` | `[3, 4, 2]` | なし |
| 合計に加わる値 | 4 | 8 | 4 | 0 |

左端は `3` か `4`、右端は `4` か `2` です。窓が 1 個増えるたびに合計は 4 増え、1 個減るたびに 4 減ります。幅が 2 から 3 に変わるところで、傾きが `+4` から `−4` に変わります。

左端を L 通り、右端を R 通り選べるとき、傾きが変わるのは幅 `1`、`L + 1`、`R + 1`、`L + R + 1` のところだけです。上の例では `L = R = 2` なので、幅 3 のところに `−4` を 2 回足します。

```swift
// (最大値, 左端の選び方, 右端の選び方)
let spans = [(5, 1, 4), (3, 1, 1), (4, 2, 2), (2, 1, 1)]
var delta = Array(repeating: 0, count: spans.count + 3)
for (value, left, right) in spans {
  delta[1] += value
  delta[left + 1] -= value
  delta[right + 1] -= value
  delta[left + right + 1] += value
}
let slopes = delta.reductions(+)
let totalsByWidth = slopes.reductions(+)
print(Array(totalsByWidth[1...spans.count]))  // [14, 13, 9, 5]
```

1 回目で傾き、2 回目で合計が得られます。どちらも初期値を省いているので、添字は窓の幅のままです。最大値が同じ要素が複数ある窓は、左端のものだけに数えるなどの規則を決めます。

### 直前 2 項からの遷移

[EDPC A · Frog 1](https://atcoder.jp/contests/dp/tasks/dp_a?lang=ja)

カエルは 1 つ先か 2 つ先の足場へ跳べます。跳ぶたびにかかる費用は、足場の高さの差の絶対値です。

`Stone` は足場の高さと、そこまでの最小費用の組です。直前の 2 つの足場を `twoBack` と `oneBack` に持ち、どちらから跳ぶと安いかを比べます。

```swift
typealias Stone = (height: Int, cost: Int)

let h = [10, 30, 40, 20]
let first: Stone = (h[0], 0)
let second: Stone = (h[1], abs(h[1] - h[0]))
let start = (twoBack: first, oneBack: second)

let states = h.dropFirst(2).reductions(start) { dp, height in
  func via(_ from: Stone) -> Int {
    from.cost + abs(height - from.height)
  }

  // 2 つの足場から費用をもらい、安い方を選ぶ
  let cost = min(via(dp.oneBack), via(dp.twoBack))
  return (twoBack: dp.oneBack, oneBack: (height, cost))
}

let costs = [first.cost] + states.map(\.oneBack.cost)
print(costs)  // [0, 20, 30, 30]
```

最後の足場へは、高さ 40 から跳ぶと `30 + 20 = 50`、高さ 30 から跳ぶと `20 + 10 = 30`。2 つ前から跳ぶ方が安くなります。

`oneBack` は 2 つ目の足場から始まるので、先頭に出発点の費用を補います。

### 直前 K 項からの遷移

[EDPC B · Frog 2](https://atcoder.jp/contests/dp/tasks/dp_b?lang=ja)

今度は K 個先まで跳べます。`via` はそのまま、費用を比べる式が `min(via(dp.oneBack), via(dp.twoBack))` から `prev.lazy.map(via).min()!` に変わります。

```swift
func frog(_ h: [Int], k: Int) -> [Int] {
  typealias Stone = (height: Int, cost: Int)
  let start: [Stone] = [(h[0], 0)]
  let states = h.dropFirst().lazy.reductions(start) { prev, height in
    func via(_ from: Stone) -> Int {
      from.cost + abs(height - from.height)
    }

    // 最大 K 個の足場から費用をもらい、最も安いものを選ぶ
    let cost = prev.lazy.map(via).min()!
    return prev.suffix(k - 1) + [(height, cost)]
  }
  return states.map(\.last!.cost)
}

print(frog([10, 30, 40, 50, 20], k: 3))  // [0, 20, 30, 40, 30]
print(frog([10, 30, 40, 20], k: 2))      // [0, 20, 30, 30]
```

K = 3 で最後の高さ 20 に跳ぶ直前、`prev` は `[(30, 20), (40, 30), (50, 40)]` です。高さ 10 の足場は 4 つ前なので候補から外れます。

`suffix(k - 1)` で末尾から最大 K − 1 個を残し、今の足場を加えます。`.lazy` で状態を順に作り、`map` で最新の費用だけを集めるので、時間は O(NK)、結果の配列を除く作業領域は O(K) です。

### 順列 DP

[EDPC T · Permutation](https://atcoder.jp/contests/dp/tasks/dp_t?lang=ja)

`1, 2, 3, 4` の並べ方のうち、隣り合う数の大小関係が `<><` となるものを数えます。最後の数が小さい方から何番目かで、通り数を分けておきます。

```swift
let rows = "<><".reductions([1]) { prev, sign in
  let prefix = prev.reductions(0, +)
  let total = prefix.last!
  return prefix.map { smaller in
    let larger = total - smaller
    // < なら新しい末尾より小さい側、> なら大きい側から通り数をもらう
    return sign == "<" ? smaller : larger
  }
}
print(rows.last!)               // [0, 1, 2, 2]
print(rows.last!.reduce(0, +))  // 5
```

| 読み込んだ記号 | 1 番目 | 2 番目 | 3 番目 | 4 番目 |
|---|---:|---:|---:|---:|
| なし | 1 | | | |
| `<` | 0 | 1 | | |
| `<>` | 1 | 1 | 0 | |
| `<><` | 0 | 1 | 2 | 2 |

例えば最後の `<` で、末尾に 3 番目に小さい数を置くとします。直前の数は、それまでの 1 番目か 2 番目なので、前の行の先頭 2 個を足して `1 + 1 = 2` 通りです。`>` なら前の行の総和から先頭 2 個の和を引きます。

新しい数を 1 個加えると、末尾に置ける順位が 1 つ増えます。`prev.reductions(0, +)` も初期値の分だけ長くなり、次の行の長さにぴったり合います。

提出時は各行の値と最終行の合計を 1,000,000,007 で割った余りにします。外側を `reduce` に替えれば、直前の行だけで計算でき、追加領域は O(n) です。

### ワーシャルフロイド法

[ABC208 D · Shortest Path Queries 2](https://atcoder.jp/contests/abc208/tasks/abc208_d?lang=ja) ・ [公式解説](https://atcoder.jp/contests/abc208/editorial/2207)

都市 1、2、…、N の順に、経由してよい都市を 1 つずつ増やします。この問題で求めるのは、**各段階での全都市間の最短時間の総和**です。そこで `reductions` に距離行列を丸ごと渡します。

入力例 1 には、都市 1 から 2 へ 3 分、都市 2 から 3 へ 2 分の一方通行の道があります。都市 2 を経由できるようになったとき、都市 1 からの最短時間はどう変わるでしょうか。

| 都市 1 からの所要時間 | 都市 1 へ | 都市 2 へ | 都市 3 へ |
|---|---:|---:|---:|
| これまでの最短時間 `row` | 0 | 3 | ∞ |
| 都市 2 を経由する場合 `via` | ∞ | 3 | 5 |
| `zip(row, via).map(min)` | 0 | 3 | 5 |

都市 2 からの最短時間は `[∞, 0, 2]` です。各要素に都市 2 までの 3 分を足すと `via` ができます。あとは行き先ごとに短い方を選ぶだけです。

コードでは都市番号を 0 始まりにしています。`k` が今回加える都市、`row[k]` がそこまでの時間、`prev[k]` がそこから各都市までの時間です。

```swift
// ABC208 D - Shortest Path Queries 2
import AcFoundation
import Algorithms

func main() {
  let (n, m): (Int, Int) = stdin()
  let inf = Int.max / 2
  let unreachable = Array(repeating: inf, count: n)
  var dist = Array(repeating: unreachable, count: n)
  for i in dist.indices { dist[i][i] = 0 }
  for _ in 0..<m {
    let (from, to, time): (Int, Int, Int) = stdin()
    dist[from - 1][to - 1] = time
  }

  let stages = dist.indices.lazy.reductions(dist) { prev, k in
    prev.map { row in
      let via = prev[k].lazy.map { row[k] + $0 }
      // 行き先ごとに、これまでの最短時間と k を経由する時間を比べる
      return zip(row, via).map(min)
    }
  }

  let total = stages
    .dropFirst()
    .joined()
    .joined()
    .filter { $0 < inf }
    .reduce(0, +)
    
  print(total)
}

main()
```

[ABC208 D の提出画面](https://atcoder.jp/contests/abc208/submit?taskScreenName=abc208_d)

`dropFirst()` で初期行列を外します。1 回目の `joined()` で行列を行に、2 回目で行を所要時間にほどきます。あとは `filter` で到達できる分だけを残し、`reduce` で足します。

| 経由できる都市 | 1 → 2 | 2 → 3 | 1 → 3 | 合計 |
|---|---:|---:|---:|---:|
| 1 | 3 | 2 | ∞ | 5 |
| 1、2 | 3 | 2 | 5 | 10 |
| 1、2、3 | 3 | 2 | 5 | 10 |

最後の 2 段階は同じ行列ですが、どちらも数えるので答えは `5 + 10 + 10 = 25` です。

到達できないときの ∞ には、2 つ足してもオーバーフローしない `Int.max / 2` を使います。都市数を N とすると、N × N の行列を N 回更新するので時間は O(N³)。ここでは `joined()` と `filter` も遅延評価されるので、全段階の値を保存せずに O(N²) の作業領域で集計できます。

### 全方位木 DP

[EDPC V · Subtree](https://atcoder.jp/contests/dp/tasks/dp_v?lang=ja)

木の各頂点について、その頂点を含む連結な頂点集合を数えます。入力例の木は `1 — 2 — 3`。頂点 2 を含めると、左右の頂点はそれぞれ「含める」「含めない」の 2 通りです。

隣の頂点に結果を渡すときは、相手の側だけを除いて掛け合わせます。

```swift
let factors = [2, 2]
let mod = 100
func multiply(_ a: Int, _ b: Int) -> Int { a * b % mod }

let prefix = factors.reductions(1, multiply)
let suffix = factors.reversed().reductions(1, multiply)

let left = prefix.dropLast()
let right = suffix.dropLast().reversed()

// 相手の方向だけを除き、左右の積を掛けて配る
let excludingNeighbor = zip(left, right).map(multiply)
print(prefix.last!)       // 4
print(excludingNeighbor)  // [2, 2]
```

各要素より左側の積が `left`、右側の積が `right` に並びます。割り算を使わずに済むので、法が 100 で 2 の逆元がなくても計算できます。

頂点 1 から見ると、頂点 2 を含める場合が 2 通り、含めない場合が 1 通りで、合わせて 3 通りです。

### 行列の区間積

[ABC456 F · Plan Holidays](https://atcoder.jp/contests/abc456/tasks/abc456_f?lang=ja) ・ [解説](https://atcoder.jp/contests/abc456/editorial/19850)

入力例 1 の 2 ケース目では、6 日間の費用が `[24, 3, 22, 39, 4, 29]` で、4 連休以上を作ります。前後がすでに休日なら、その日も無料で休日にできます。

1 日分の遷移を 2 × 2 の行列にします。行は前日、列は当日の状態です。無料の日は連続できないので、`[free][free]` を ∞ にします。

```swift
typealias Matrix = [[Int]]
let (free, paid) = (0, 1)
let inf = 1 << 60
let identity = [[0, inf], [inf, 0]]
let costs = [24, 3, 22, 39, 4, 29]
let days = costs.map { cost in [[inf, cost], [0, cost]] }

func join(_ left: Matrix, _ right: Matrix) -> Matrix {
  left.map { row in
    [free, paid].map { end in
      let viaFree = row[free] + right[free][end]
      let viaPaid = row[paid] + right[paid][end]
      return min(viaFree, viaPaid)
    }
  }
}
```

左の区間の最終日が無料なら `viaFree`、有料なら `viaPaid` です。境目の状態ごとに両区間の費用を足し、安い方を取ります。これが min-plus 行列積です。

4 日ごとに区切ると、2〜5 日目は左のブロックの末尾 3 日と右のブロックの先頭 1 日です。

```swift
let blocks = Array(days.chunks(ofCount: 4))
let tails = blocks[0].reversed().reductions(identity) { suffix, day in
  join(day, suffix)
}
let heads = blocks[1].reductions(identity, join)
let window = join(tails[3], heads[1])

let startOnDay2 = window[free][paid]
let startOnDay1 = costs[0] + window[paid][paid]
print(min(startOnDay2, startOnDay1))  // 29
```

2 日目から休むなら、直前を仮に `free` と置いて 2 日目の支払いを必須にします。1 日目から休むなら、その日の費用を払って `paid` から始めます。どちらも 5 日目は有料です。

ここでは 2、3、5 日目に支払い、4 日目を無料にすると `3 + 22 + 4 = 29` です。

`tails` では右から読みながら、新しい行列を**左から**掛けます。`join(day, suffix)` を `join(suffix, day)` にすると、費用の並びが `[3, 22, 39, 4]` から `[39, 22, 3, 4]` に変わり、結果も `29` から `46` に変わります。
