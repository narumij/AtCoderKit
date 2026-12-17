# Swift Algorithms 競プロ逆引き

表では `a` を長さ n の整数配列、`b` を昇順にソートした配列とする。添字は 0 始まり、区間は半開区間 `[l, r)` とする。

## よく使う操作

### 位置・塊・組合せ

| 競プロ用語 | 書き方 | 覚えておくこと | 問題例 |
|---|---|---|---|
| ランレングス圧縮（RLE） | `a.chunked(on: { $0 })` | 値と連続する部分列の組。長さは部分列の count | [ABC019 B](https://atcoder.jp/contests/abc019/tasks/abc019_2) 文字と連続数 |
| 単調非減少区間の分割 | `a.chunked(by: <=)` | 隣同士を比較する | [ABC139 C](https://atcoder.jp/contests/abc139/tasks/abc139_c) 逆順にして非減少区間を探す |
| 隣接差分 | `a.adjacentPairs().map { $1 - $0 }` | 末尾と先頭はつながらない | [ABC212 B](https://atcoder.jp/contests/abc212/tasks/abc212_b) 隣接差がすべて 1（mod 10）か判定 |
| 出現位置表 | `a.indices.grouped { a[$0] }` | 値ごとに添字が昇順に並ぶ | [ABC248 D](https://atcoder.jp/contests/abc248/tasks/abc248_d) 区間内の出現回数 |
| 最終出現位置 | `a.indices.keyed { a[$0] }` | 同じキーでは最後の添字が残る | [ABC053 B](https://atcoder.jp/contests/abc053/tasks/abc053_b) 最後の Z |
| 初出位置 | `a.indices.reversed().keyed { a[$0] }` | 添字を逆順にたどる | [典型 027](https://atcoder.jp/contests/typical90/tasks/typical90_aa) 初回の登録だけ出力 |
| 重複除去 | `a.uniqued()` | 初出順を保つ | [ABC164 C](https://atcoder.jp/contests/abc164/tasks/abc164_c) 景品の種類数 |
| 座標圧縮 | `a.uniqued().sorted()` | 昇順の値から順位表を作る | [ABC213 C](https://atcoder.jp/contests/abc213/tasks/abc213_c) 行と列を別々に圧縮 |
| 全部分集合列挙 | `a.indices.combinations(ofCount: 0...)` | 空集合を含み、要素数の少ない順に列挙する | [ABC167 C](https://atcoder.jp/contests/abc167/tasks/abc167_c) 購入する本の組合せ |

特に `indices` に対して `grouped` や `keyed` を使うと、配列の値から元の位置を引ける。

### reductions（累積）

| 競プロ用語 | 書き方 | 覚えておくこと | 問題例 |
|---|---|---|---|
| 累積和 | `a.reductions(0, +)` | 先頭の 0 を含む n+1 個 | [鉄則 A06](https://atcoder.jp/contests/tessoku-book/tasks/math_and_algorithm_ai) 期間の来場者数 |
| 2 次元・3 次元累積和 | `reductions` と `zip` | 行や面を丸ごと累積する（転置不要） | [鉄則 A08](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_h) 長方形、[ABC366 D](https://atcoder.jp/contests/abc366/tasks/abc366_d) 直方体 |
| 累積 XOR | `a.reductions(0, ^)` | 区間の両端の累積値を XOR する | [ABC365 E](https://atcoder.jp/contests/abc365/tasks/abc365_e) 各ビットで累積 XOR の 0 と 1 を数える |
| 累積最大値 | `a.reductions(Int.min, max)` | 初期値を含めなければ `a.reductions(max)` | [鉄則 A10](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_j) 工事区間の左右、[ABC182 D](https://atcoder.jp/contests/abc182/tasks/abc182_d) 累積和の最大値 |
| しゃくとり法 | `a.indices.lazy.reductions(a.startIndex) { e, l in … }` | 右端を前の位置から伸ばして次の左端へ引き継ぐ | [鉄則 A13](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_m) 差が K 以下の組 |
| ダブリング | `(1..<30).reductions(next) { p, _ in p.map { p[$0] } }` | 1 回の移動先から 2、4、8、… 回の移動先を作る | [鉄則 A57](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_be) Y 日後の穴 |

### partitioningIndex（二分探索）

| 競プロ用語 | 書き方 | 覚えておくこと | 問題例 |
|---|---|---|---|
| 二分探索・lower_bound | `b.partitioningIndex { $0 >= x }` | x 以上の最初の位置 | [ABC231 C](https://atcoder.jp/contests/abc231/tasks/abc231_c) 身長 x 以上の人数 |
| 二分探索・upper_bound | `b.partitioningIndex { $0 > x }` | x より大きい最初の位置 | [ABC172 C](https://atcoder.jp/contests/abc172/tasks/abc172_c) 残り時間で読める冊数 |
| 答えで二分探索 | `(lo..<hi).partitioningIndex { ok($0) }` | 半開区間で書くと添字が値そのもの | [鉄則 A12](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_l) K 枚刷れる最短の時刻 |
| 最長増加部分列（LIS） | `l.partitioningIndex { $0 >= x }` | 長さごとの末尾の最小値を置き換える | [鉄則 A24](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_x) LIS の長さ |

### ループの書き換え

解法そのものではないが、添字のループや入れ子を短く書ける。`h`・`w` は行数と列数、`k` は正の整数、`predicate` は要素を受け取って Bool を返す関数とする。

| ループ | 書き方 | 覚えておくこと | 問題例 |
|---|---|---|---|
| 二重ループ | `product(0..<h, 0..<w)` | 行優先で `(i, j)` を列挙する。`where` で絞り込める | [ABC051 B](https://atcoder.jp/contests/abc051/tasks/abc051_b) X と Y を全探索して Z を決める |
| 8 近傍 | `product(-1...1, -1...1).filter { $0 != (0, 0) }` | 自分自身の `(0, 0)` を除く | [ABC075 B](https://atcoder.jp/contests/abc075/tasks/abc075_b) 周囲の爆弾を数える |
| `i < j` の組 | `a.indices.combinations(ofCount: 2)` | `[i, j]` の配列が辞書順に並ぶ。3 重なら `ofCount: 3` | [ABC234 B](https://atcoder.jp/contests/abc234/tasks/abc234_b) 2 点間の最大距離、[ABC089 C](https://atcoder.jp/contests/abc089/tasks/abc089_c) 頭文字を 3 種類選ぶ |
| k 個ずつ区切る | `a.chunks(ofCount: k)` | 最後の塊は k 個未満のことがある | — |
| k 回繰り返す | `a.cycled(times: k)` | 配列を k 個つなげたものを作らずに回る | — |
| 末尾の連続部分 | `a.suffix(while: predicate)` | 条件を満たす末尾の要素を返す | — |

## 知っていると便利な操作

表の `v` は変更可能な配列とする。

| 競プロ用語 | 書き方 | 覚えておくこと | 問題例 |
|---|---|---|---|
| 固定長スライド窓 | `a.windows(ofCount: k)` | k > 0。長さ k に満たない窓は出ない | [ABC375 A](https://atcoder.jp/contests/abc375/tasks/abc375_a) 幅 3 で #.# を探す |
| 円環の隣接ペア | `a.cycled().prefix(a.count + 1).adjacentPairs()` | 末尾と先頭も組にする | [ABC160 C](https://atcoder.jp/contests/abc160/tasks/abc160_c) 湖を一周する各辺の長さ |
| k 個ごとの抽出 | `a.striding(by: k)` | k > 0。添字 0, k, 2k, … を取る | [ABC323 A](https://atcoder.jp/contests/abc323/tasks/abc323_a) `dropFirst()` で偶数番目の文字を調べる |
| 添字付き列挙 | `a.indexed()` | スライスでも元の添字を保つ | [ABC142 C](https://atcoder.jp/contests/abc142/tasks/abc142_c) 到着順と生徒番号の組 |
| 最小値・最大値の同時取得 | `a.minAndMax()` | 空なら nil | [ABC064 B](https://atcoder.jp/contests/abc064/tasks/abc064_b) 両端の距離 |
| argmin・argmax の同時取得 | `a.indices.minAndMax { a[$0] < a[$1] }` | 同値なら最小は先頭、最大は末尾の添字 | [ABC321 B](https://atcoder.jp/contests/abc321/tasks/abc321_b) 最高点と最低点を 1 件ずつ除く |
| 上位 K 件 | `a.max(count: k)` | 大きい方から k 個を選び、昇順で返す | [ABC067 B](https://atcoder.jp/contests/abc067/tasks/abc067_b) 長い棒を K 本 |
| 下位 K 件 | `a.min(count: k)` | 小さい方から k 個を選び、昇順で返す | [ABC171 B](https://atcoder.jp/contests/abc171/tasks/abc171_b) 安い果物を K 個 |
| 重複を除いた順列 | `a.uniquePermutations()` | 同じ値の入れ替えを重複して数えない | [ABC215 C](https://atcoder.jp/contests/abc215/tasks/abc215_c) 入力をソートして辞書順で K 番目 |
| 包除原理 | `d.combinations(ofCount: 1...)` | 空でない部分集合を列挙し、要素数が奇数なら足し、偶数なら引く | [鉄則 B31](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_dd) 3・5・7 のいずれかで割り切れる数 |
| 配列の巡回シフト | `v.rotate(toStartAt: k)` | 添字 k の要素が先頭になるように変更する | [ABC223 B](https://atcoder.jp/contests/abc223/tasks/abc223_b) 全回転の最小・最大 |
| 条件による二分割 | `a.partitioned(by: predicate)` | false 側と true 側の配列を返す | [ABC155 B](https://atcoder.jp/contests/abc155/tasks/abc155_b) 偶数だけを検査 |
| 安定二分割 | `v.stablePartition(by: predicate)` | 各側の順序を保って配列を並べ替え、true 側の開始位置を返す | [ABC294 A](https://atcoder.jp/contests/abc294/tasks/abc294_a) 偶数を元の順に出力 |

以下のコードは上から順に実行できる。

```swift
import AtCoderKit

let a = [3, 3, 1, 3, 2, 2]
let (l, r, x) = (1, 5, 3)
```

## 出現位置表から区間内の頻度を求める

配列が変化せず、値と区間を指定するクエリが多いときに使う。値そのものをグループ化すると位置が失われるので、**添字を値でグループ化する**。

```swift
let positions = a.indices.grouped { a[$0] }  // 3 → [0, 1, 3]
let p = positions[x] ?? []
let frequency = p.bisectLeft(r) - p.bisectLeft(l)  // 3 - 1 = 2
```

`p.bisectLeft(t)` は t 未満の位置の個数。両端とも左境界を使うと、l を含み r を除ける。未出の値や空区間の答えは 0。問題の入力が 1 始まりの閉区間 [L, R] なら `l = L - 1`、`r = R` とする。

`grouped` の実装は標準の `Dictionary(grouping: a.indices, by: { a[$0] })` と同じ。

辞書操作を平均 O(1) とすると、前処理は時間・空間ともに O(n)。x の出現回数を m とすると、1 問あたり O(1 + log(m + 1))。辞書のキーの列挙順には依存しない。

### 初出・最終位置だけ欲しいとき

```swift
let last = a.indices.keyed { a[$0] }              // last[3] == 3
let first = a.indices.reversed().keyed { a[$0] }  // first[3] == 0
```

同じキーの要素をすべて残すのが `grouped`、最後の一つを残すのが `keyed`。逆順にする対象は添字なので、得られるのは元の配列での位置。各表は平均 O(n) 時間、異なる値の数を u として O(u) 空間。

### 逆順列と argmin・argmax

```swift
let perm = [2, 0, 1]
let inverse = perm.indices.keyed { perm[$0] }  // 0 → 1、1 → 2、2 → 0
let extrema = a.indices.minAndMax { a[$0] < a[$1] }
// extrema?.min == 2、extrema?.max == 3
```

順列なら各値の出現位置が一意なので、最終位置表がそのまま逆順列になる。値が 1 始まりでも、得られる位置は 0 始まり。配列で逆順列が必要なら、値域が 0..<n の場合は `inv[perm[i]] = i` と直接書き込める。

`minAndMax` は O(n) で両端を同時に探す。空なら nil。この例の最大値 3 は添字 0、1、3 にあり、最後の 3 を返す。

## ランレングス圧縮（連長圧縮）と単調区間

```swift
let runs = a.chunked(on: { $0 }).map { (value, part) in
    (value, part.count)
}
// [(3, 2), (1, 1), (3, 1), (2, 2)]

let blocks = a.chunked(by: <=).map { Array($0) }
// [[3, 3], [1, 3], [2, 2]]
```

`chunked(on:)` はキーと部分列の組を返す。離れた 3 は別の塊になる。長さだけなら `part.count` で十分。配列では全体で O(n)。

`chunked(by:)` は左隣と現在の要素が条件を満たす間、同じ塊を延ばす。非減少なら `<=`、狭義増加なら `<`。分割は重ならないので、山の頂点を左右両方に含めたい場合は別途扱う。

## 座標圧縮

```swift
let values = a.uniqued().sorted()                 // [1, 2, 3]
let rank = values.indices.keyed { values[$0] }
let compressed = a.map { rank[$0]! }              // [2, 2, 0, 2, 1, 1]
```

`values[i]` で元の値に戻せる。強制アンラップは a の全要素を登録済みだから使える。未知の値の挿入順位なら `values.bisectLeft(x)`。重複除去と辞書には Hashable、ソートには Comparable が必要。平均 O(n + u log u) 時間。

Hashable を要求できない場合は、ソート後に隣接する同値をまとめて二分探索で順位を引ける。Comparable だけで O(n log n) 時間。

```swift
let distinct = a.sorted().chunked(on: { $0 }).map { $0.0 }
let ranks = a.map { distinct.bisectLeft($0) }  // compressed と同じ
```

## 全部分集合列挙

```swift
var subsetCount = 0
for subset in a.indices.combinations(ofCount: 0...) {
    if subset.reduce(0, { $0 + a[$1] }) == 3 {
        subsetCount += 1
    }
}
// subsetCount == 5（3 が単独で 3 通り、1 と 2 の組が 2 通り）
```

同じ値でも添字が違えば別の選択になる。値だけが必要なら `a.combinations(ofCount: 0...)` でもよい。全件を配列に保存せず順次処理する。各部分集合の要素をすべて読むと合計 O(n·2ⁿ) かかる。

## 累積和・累積 XOR・累積最大値

```swift
let sum = a.reductions(0, +)  // [0, 3, 6, 7, 10, 12, 14]
let rangeSum = sum[r] - sum[l]  // 9
let xor = a.reductions(0, ^)
let rangeXor = xor[r] ^ xor[l]
let maxima = a.reductions(max)  // [3, 3, 3, 3, 3, 3]
```

初期値ありなら空入力でも初期値が一つ残る。初期値なしなら先頭要素から始まり、空入力では空。前処理 O(n)、区間和・区間 XOR は O(1)。累積最大値から両端の差で区間最大値は求められない。

## しゃくとり法

```swift
let k = 6
let ends = a.indices.lazy.reductions(a.startIndex) { e, l in
    (max(e, l)..<a.endIndex).first { sum[$0 + 1] - sum[l] > k } ?? a.endIndex
}
let pairs = zip(a.indices, ends.dropFirst()).reduce(0) { $0 + $1.1 - $1.0 }
// pairs == 12（和が 6 以下の空でない区間の数）
```

左端 l ごとに、区間 [l, e) の和が k を超える最初の e を探す。要素が非負なら l を進めても e は戻らないので、前の左端の e から `first(where:)` で伸ばし、`reductions` で次の左端へ引き継ぐ。`sum` は上の累積和。

右端は全体で n 回しか進まないので O(n)。`lazy` を付けると右端の列を配列に作らず、累積和以外の追加領域は O(1)。初期値は位置なので `a.startIndex` と書く。`reductions` は初期値も返すので、各左端の右端は `dropFirst()` の後に並ぶ。

## 2 次元・3 次元累積和

`reductions` の初期値を 0 の行にすると、行ごとの累積和を上から順に足せる。3 次元では初期値を 0 の面にして、各面の 2 次元累積和を足す。`prefix2` と `prefix3` はこの例で定義する関数。

```swift
func prefix2(_ a: [[Int]]) -> [[Int]] {
    let zero = Array(repeating: 0, count: (a.first?.count ?? 0) + 1)
    return a.reductions(zero) { prev, row in
        zip(prev, row.reductions(0, +)).map(+)
    }
}

func prefix3(_ a: [[[Int]]]) -> [[[Int]]] {
    let row = Array(repeating: 0, count: (a.first?.first?.count ?? 0) + 1)
    let zero = Array(repeating: row, count: (a.first?.count ?? 0) + 1)
    return a.reductions(zero) { prev, plane in
        zip(prev, prefix2(plane)).map { zip($0, $1).map(+) }
    }
}

let grid = [[1, 2, 3], [4, 5, 6]]
let s2 = prefix2(grid)
// [[0, 0, 0, 0],
//  [0, 1, 3, 6],
//  [0, 5, 12, 21]]
let s3 = prefix3([grid, [[7, 8, 9], [10, 11, 12]]])
// s3[2][2][3] == 78
```

各軸の先頭に 0 の境界が付く。`s2[y][x]` は先頭 y 行・先頭 x 列の和、`s3[z][y][x]` はその範囲を先頭 z 面まで足した和。たとえば行 `0..<2`、列 `1..<3` の長方形の和は `s2[2][3] - s2[0][3] - s2[2][1] + s2[0][1]` で 16 になる。

前処理は 2 次元で O(HW)、3 次元で O(DHW)。`zip` は短い側で終了するので、行の長さと各面の形がそろった入力を使う。

## ダブリング

毎日、今いる穴から決まった次の穴へ移動する。鉄則 A57 のように出発点と日数を何度も指定される場合は、全出発点について 1、2、4、8、… 日後の移動先を先に求めておく。

```swift
// 鉄則 A57 の入力例 1。穴番号を 0 始まりに変換する。
let next = [2, 4, 1, 7, 6, 5, 3].map { $0 - 1 }
let jump = (1..<30).reductions(next) { p, _ in
    p.map { p[$0] }
}

func destination(from start: Int, after days: Int) -> Int {
    var v = start
    for bit in jump.indices where days & (1 << bit) != 0 {
        v = jump[bit][v]
    }
    return v
}

let hole = destination(from: 2 - 1, after: 13) + 1  // 3（1 始まり）
```

`p` が d 日後の移動先なら、`p[p[v]]` は 2d 日後の移動先。`p.map { p[$0] }` でこれを全出発点について計算する。`reductions` は初期値も返すので、最初の行 `jump[0]` が 1 日後、`jump[i]` が 2ⁱ 日後になる。

13 日なら 13 = 1 + 4 + 8 なので、現在地を 0、2、3 行目で順に更新する。A57 の上限は 10⁹ 日で 2³⁰ 未満だから 30 行で足りる。最大日数を D（正整数）とすると必要な行数は `Int.bitWidth - D.leadingZeroBitCount`。行数を B として、前処理は時間・空間ともに O(nB)、クエリは 1 件 O(B)。

## 累積和の上を探す

```swift
let length = sum.partitioningIndex { $0 >= 8 }  // 4
```

`sum` は前節の累積和で、length は和が 8 以上になる最短の接頭辞の長さ。全要素が非負なので累積和は単調に増加または停滞する。負数が混じると述語が true から false に戻ることがあり、この探索は保証されない。未達なら `sum.endIndex` が返るので添字アクセス前に確認する。

## bisect の左右を述語で書く

```swift
let b = a.sorted()  // [1, 2, 2, 3, 3, 3]
let lo = b.partitioningIndex { !($0 < x) }  // b.bisectLeft(x)  == 3
let hi = b.partitioningIndex { x < $0 }     // b.bisectRight(x) == 6
let count = hi - lo                         // 3
```

めぐる式二分探索のように単調な判定で境界を探すには `partitioningIndex` を使う。全要素が true なら startIndex、すべて false なら endIndex。返るのは元の添字で、ArraySlice では 0 始まりとは限らない。配列への途中挿入では、位置を求めた後の要素移動に O(n) かかる。

## 答えで二分探索

```swift
let side = (0..<100).partitioningIndex { $0 * $0 >= 50 }  // 8
```

配列を作らずに、値の範囲そのものを探索できる。`Range<Int>` の添字は値そのものなので、返った位置がそのまま答えになる。`ClosedRange<Int>` の添字は値ではなく `.inRange(_:)` などの列挙型なので、上限を含めたいときも `lo..<hi + 1` と半開区間で書く。判定に O(n) かかるなら全体で O(n log(hi − lo))。

## 最長増加部分列（LIS）

```swift
var tails: [Int] = []
for x in a {
    let i = tails.partitioningIndex { $0 >= x }
    if i == tails.endIndex {
        tails.append(x)
    } else {
        tails[i] = x
    }
}
// tails.count == 2（例えば 1, 3 や 1, 2）
```

`tails[i]` は長さ i + 1 の増加部分列の末尾として最小の値。O(n log n)。狭義増加なら `>=`、広義増加なら `>` で探す。`tails` は部分列そのものではない。

## ループの書き換え

```swift
let (h, w) = (2, 3)
var black = 0
for (i, j) in product(0..<h, 0..<w) where (i + j).isMultiple(of: 2) {
    black += 1
}
// black == 3（市松模様の黒マス）

let around = product(-1...1, -1...1).filter { $0 != (0, 0) }  // 8 方向
let widest = a.indices.combinations(ofCount: 2).map { p in abs(a[p[0]] - a[p[1]]) }.max()  // 2
let points = [1, 2, 3, 4, 5, 6].chunks(ofCount: 2).map { ($0.first!, $0.last!) }
// [(1, 2), (3, 4), (5, 6)]
let repeated = String("ab".cycled(times: 3))  // "ababab"
let zeros = "1200".suffix(while: { $0 == "0" }).count  // 2
```

`product` の 2 つ目の引数は外側の要素ごとに最初から読み直すので、`Collection` を渡す。`combinations` は組ごとに配列を作るので、n² 個の組を回すと割り当ても n² 回になる。`i < j` の 2 重ループで定数倍が厳しいときは、素直な `for` に戻す。

## 計算量と結果の注意点

| API | 注意点 |
|---|---|
| `max(count:)`・`min(count:)` | どちらも昇順。1.2.1 では小さい K に対してソート済み配列に挿入するため、最悪 O(nK) 回の要素移動が起こる。配列で K が大きい場合は内部で全体をソートする |
| `windows(ofCount:)` | 次の窓への移動は O(1)。各窓を毎回合計すると O((n−k+1)k) |
| `uniqued()` | 初出順を保つ。昇順が必要なら別途ソートする |
| `keyed(by:)` | 既定では同じキーの値が上書きされる。全件残すなら `grouped(by:)` |
| `partitioningIndex(where:)` | 判定が O(1) なら RandomAccessCollection で O(log n)。それ以外では添字の移動に O(n) かかり得る。`ClosedRange<Int>` に使うと返るのは値ではなく `ClosedRange<Int>.Index` |
| `reductions` | 配列を返すので途中の値をすべて持つ。最後の値だけなら `reduce`、順に使うだけなら `lazy.reductions` |
| `uniquePermutations()` | 長さ n の順列を一つ生成するたびに O(n) かかる |
| `cycled()` | 非空なら無限に続く。配列化する前に `prefix` などで長さを制限する |

窓の和なら `sum[i+k] - sum[i]` で全窓を O(n) で処理できる。窓の最大値なら単調キューを検討する。上位 K 件をデータの追加に合わせて更新するなら、サイズ K のヒープも候補になる。

## AtCoderKit で使える既存機能との使い分け

| 機能 | 選び方 |
|---|---|
| 1 次元累積和 | 既存の `prefixSum` は 1 次元版が非推奨。配列全体なら `reductions(0, +)` を使う |
| 2 次元・3 次元累積和 | 多次元版の `prefixSum` が使える。上の例のように `reductions` と標準の `zip`・`map` でも書ける |
| Bisect | 昇順配列の左右の境界には AcFoundation の `bisectLeft`・`bisectRight` が使える。両方とも上の述語で表せるため、内部実装を `partitioningIndex` に委譲する案を実験中 |
| 高速順列 | 辞書順に重複を除いて列挙するなら `a.sorted().nextPermutations()` で内部バッファを再利用できる。結果を保持する場合は次に進む前に配列にコピーする |
| 赤黒木の境界探索 | キーを指定できる場合は木の `lowerBound`・`upperBound` を使う。木を直接降りるので O(log n) で位置を求められる |
