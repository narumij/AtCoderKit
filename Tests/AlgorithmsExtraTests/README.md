# 全探索で何を書かずに済むか

直積や桁列を使う前後で、同じ問題の解答を比べる。
行数は置き換える部分だけを数え、空行とコメントを除いた。入力や答えの計算など、共通の部分は省いている。

| 問題 | 試作 | 行数 | 省ける処理 |
|---|---|---:|---|
| [ABC367 C](https://atcoder.jp/contests/abc367/tasks/abc367_c) | [cartesianProduct](../../Sources/AlgorithmsExtra/Enumeration/CartesianProduct.swift) | 13 → 4 | 再帰と配列の追加・取り消し |
| [ABC404 D](https://atcoder.jp/contests/abc404/tasks/abc404_d) | [repeatedPermutations](../../Sources/AlgorithmsAdvance/Enumeration/RepeatedPermutations.swift) | 8 → 1 | 列の総数の計算と三進数への変換 |
| [鉄則 A04](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_d) | [String](../../Sources/CheatCoder/Math/Digits.swift) | 2 → 1 | 先頭に足すゼロの個数の計算 |
| [ABC324 D](https://atcoder.jp/contests/abc324/tasks/abc324_d) | `[Character]` | 3 → 2 | 平方数のゼロ埋めと比較用の文字列への変換 |
| [ABC357 C](https://atcoder.jp/contests/abc357/tasks/abc357_c) | `[Int]` | 7 → 2 | 行と列を同時に3で割るループ。別途1行で桁列を用意する |
| [ABC362 B](https://atcoder.jp/contests/abc362/tasks/abc362_b)・[数学とアルゴリズム 032](https://atcoder.jp/contests/math-and-algorithm/tasks/math_and_algorithm_af) | [pairs](../../Sources/CheatCoder/Enumeration/Pairs.swift) | 同じ | 2点を配列から取り出す添字 |
| [ABC383 B](https://atcoder.jp/contests/abc383/tasks/abc383_b) | `pairs` | 同じ | 加湿器を置く2マスの取り出し |
| [ABC392 D](https://atcoder.jp/contests/abc392/tasks/abc392_d) | `indices.pairs()` | 同じ | サイコロの番号を取り出す添字 |

`import Algorithms` と `import AlgorithmsExtra` で、Swift Algorithms の2引数版と AlgorithmsExtra の直積を両方使える。

## ABC367 C — 位置ごとに選べる値が違う

第 `i` 項は `1...r[i]` から選ぶ。和が `x[1]` の倍数になる列を辞書順に出力する。

**変更前**

```swift
var a = [Int]()
func dfs() {
  if a.count == x[0] {
    if a.reduce(0, +) % x[1] == 0 { print(a.map(String.init).joined(separator: " ")) }
    return
  }
  for v in 1...r[a.count] {
    a.append(v)
    dfs()
    a.removeLast()
  }
}
dfs()
```

**変更後**

```swift
let ranges = r.map { 1...$0 }
for a in ranges.cartesianProduct() where a.reduce(0, +) % x[1] == 0 {
  print(a.map(String.init).joined(separator: " "))
}
```

右端の値から先に進むので、各範囲を昇順に渡すとそのまま辞書順になる。
途中まで選んだ時点で候補を絞れる問題では、再帰を残すと残りの列挙を省ける。

## 列の数が決まっているとき — 三重ループをタプルで受け取る

[Parameter Pack 版](../../Sources/AlgorithmsExtra/Enumeration/Product.swift) では、列ごとに要素の型を変えられる。
例えば、番号・ラベル・フラグの全8通りを調べる三重ループを、7行から3行にまとめられる。

**変更前**

```swift
for i in 1...2 {
  for label in ["A", "B"] {
    for flag in [true, false] {
      print(i, label, flag)
    }
  }
}
```

**変更後**

```swift
for (i, label, flag) in product(1...2, ["A", "B"], [true, false]) {
  print(i, label, flag)
}
```

一番右の `flag` が最初に変わる。三重ループと同じ順序で、各組を `(Int, String, Bool)` として受け取れる。

| 列の数をいつ決めるか | 呼び出し方 | 1組の型 |
|---|---|---|
| ABC367 C のように入力を読んで決める | `ranges.cartesianProduct()` | `[Int]` |
| 上の例のようにコードを書く時点で決まっている | `product(numbers, labels, flags)` | `(Int, String, Bool)` |

Swift Algorithms を一緒に使う場合、2引数の `product(a, b)` は既存の実装が優先される。試作側に `@_disfavoredOverload` を付けて、両方の候補が競合するのを避けている。

## ABC404 D — 全ての位置で同じ値を選べる

動物園ごとに訪問回数を 0、1、2 回から選ぶ。以下は訪問回数 `cnt` が決まるまでの部分。

**変更前**

```swift
var total = 1
for _ in 0..<n { total *= 3 }
for m in 0..<total {
  var t = m, cnt = [Int]()
  for _ in 0..<n {
    cnt.append(t % 3)
    t /= 3
  }
```

**変更後**

```swift
import AlgorithmsAdvance

for cnt in (0..<3).repeatedPermutations(ofCount: n) {
```

元のコードは先頭の動物園から、試作は末尾の動物園から回数が変わる。
全候補の最小費用を求めるので答えは変わらない。

元の順序を保つ場合は、`for m` の内側だけを次の1行に置き換えられる。

```swift
let cnt = Array([Int](m, radix: 3, minimumWidth: n).reversed())
```

## 鉄則 A04 — 10桁の二進表記を出力する

**変更前**

```swift
let s = String(Int(readLine()!)!, radix: 2)
print(String(repeating: "0", count: 10 - s.count) + s)
```

**変更後**

```swift
print(String(Int(readLine()!)!, radix: 2, minimumWidth: 10))
```

`minimumWidth` は最小桁数を指定する。桁が多いときは切り捨てない。

[桁列のイニシャライザ](../../Sources/CheatCoder/Math/Digits.swift) は、次の処理に合わせて型を選べる。

| 用途 | 呼び出し | 結果 |
|---|---|---|
| 出力する | `String(123, radix: 10, minimumWidth: 4)` | `"0123"` |
| 桁ごとに計算する | `[Int](123, radix: 10, minimumWidth: 4)` | `[0, 1, 2, 3]` |
| 文字として比較する | `[Character](123, radix: 10, minimumWidth: 4)` | `["0", "1", "2", "3"]` |
| UTF-8の入力と比較する | `[UInt8](123, radix: 10, minimumWidth: 4)` | `[48, 49, 50, 51]` |

試作は非負整数を扱う。`[Int]` の基数は2以上、文字表現の基数は2〜36で、英字は小文字になる。
ゼロ埋めが不要なら `minimumWidth` を省ける。`String` ではその場合、Swift標準のイニシャライザが使われる。

## ABC324 D — 先頭のゼロも含めて桁を比較する

入力と平方数をそれぞれ桁順に並べる。入力の読み込みとループ内の判定を抜き出した。

**変更前**

```swift
let s = String(readLine()!.sorted())
// ...
let t = String(i * i)
if String((String(repeating: "0", count: n - t.count) + t).sorted()) == s { ans += 1 }
```

**変更後**

```swift
let s = readLine()!.sorted()
// ...
if [Character](i * i, radix: 10, minimumWidth: n).sorted() == s { ans += 1 }
```

## ABC357 C — 行と列の同じ桁を調べる

行番号と列番号を三進数で表し、両方が 1 になる桁があれば白くする。

**変更前（マスごと）**

```swift
var a = i, b = j
while a > 0 || b > 0 {
  if a % 3 == 1 && b % 3 == 1 { return "." }
  a /= 3
  b /= 3
}
return "#"
```

**変更後**

辺の長さ `size` が決まったところで、行と列に共通の桁列を用意する。

```swift
let digits = (0..<size).map { [Int]($0, radix: 3, minimumWidth: n) }
```

各マスでは同じ位置の桁を比較する。桁数をそろえておくと、`zip` で上位から対応する。

```swift
let white = zip(digits[i], digits[j]).contains { $0 == 1 && $1 == 1 }
return white ? "." : "#"
```

## ABC362 B・数学とアルゴリズム 032 — 2点間の距離を求める

ABC362 B は3辺の長さの二乗をソートする。032 は同じ計算の末尾を `.min()!` にして最小値を取る。

**変更前**

```swift
let d = p.combinations(ofCount: 2).map { q in
  let x = q[0][0] - q[1][0], y = q[0][1] - q[1][1]
  return x * x + y * y
}.sorted()
```

**変更後**

```swift
let d = p.pairs().map { a, b in
  let x = a[0] - b[0], y = a[1] - b[1]
  return x * x + y * y
}.sorted()
```

## ABC383 B — 加湿器を置く2マスを選ぶ

**変更前**

```swift
print(f.combinations(ofCount: 2).map { c in
  f.count { near(c[0], $0) || near(c[1], $0) }
}.max()!)
```

**変更後**

```swift
print(f.pairs().map { a, b in
  f.count { near(a, $0) || near(b, $0) }
}.max()!)
```

## ABC392 D — 2個のサイコロを番号で選ぶ

出目の頻度表 `f` と面数を含む入力 `d` を同じ番号で参照するので、添字の組を選ぶ。

**変更前**

```swift
print(d.indexCombinations(ofCount: 2).map { p -> Double in
  let hits = f[p[0]].reduce(0) { $0 + $1.value * f[p[1]][$1.key, default: 0] }
  return Double(hits) / Double(d[p[0]][0] * d[p[1]][0])
}.max()!)
```

**変更後**

```swift
print(d.indices.pairs().map { i, j -> Double in
  let hits = f[i].reduce(0) { $0 + $1.value * f[j][$1.key, default: 0] }
  return Double(hits) / Double(d[i][0] * d[j][0])
}.max()!)
```
