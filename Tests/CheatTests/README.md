# CheatTests

競プロ用語から Swift の書き方を引くための場所です。テストターゲットの中で日本語名を入力すると、Xcode の補完に候補が出ます。日本語名はすべて非推奨にしてあり、警告で英語の呼び出し方を示します。Fix-it が出るものは、そのまま英語名に置き換えられます。

- 日本語名のコメントに、用途・前提・短い入力例と結果を書いています。
- `総和`・`総積` のように標準の式で書くものは、警告の文面に式だけを出します。
- ※ の付いたものは実装が `Tests/ExperimentalTests` にあり、CheatTests からは参照できません。日本語名を呼ぶと置き場所を出して止まります。提出ではファイルごと写します。
- 英語名のうち CheatTests で定義したもの（`prefixSum()`、`imos(_:count:)` など）は AtCoderKit に入っていません。提出では関数ごと写します。

## 鉄則本の問題別対応表

[鉄則本の問題一覧](https://atcoder.jp/contests/tessoku-book/tasks) のうち、CheatTests の名前で書き始められる問題です。1 問に複数の処理を使うものは、使う順に並べています。

### 1 章 アルゴリズムと計算量

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A03 Two Cards](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_c) | `直積` | `product(_:_:)` |
| [A05 Three Cards](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_e) | `直積` | `product(_:_:)` |
| [B03 Supermarket 1](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cb) | `組合せ` | `combinations(ofCount:)` |

### 2 章 累積和

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A06 How Many Guests?](https://atcoder.jp/contests/tessoku-book/tasks/math_and_algorithm_ai) | `累積和` | `prefixSum()` |
| [A07 Event Attendance](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_g) | `いもす法` | `imos(_:count:)` |
| [A08 Two Dimensional Sum](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_h) | `二次元累積和` | `prefixSum(_:)` |
| [A09 Winter in ALGO Kingdom](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_i) | `二次元いもす法` | `imos(_:height:width:)` |
| [A10 Resort Hotel](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_j) | `区間外の最大値` | `maximumOutsideRange()` |
| [B06 Lottery](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ce) | `累積和` | `prefixSum()` |
| [B07 Convenience Store 2](https://atcoder.jp/contests/tessoku-book/tasks/math_and_algorithm_al) | `いもす法` | `imos(_:count:)` |
| [B08 Counting Points](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cg) | `二次元累積和` | `prefixSum(_:)` |
| [B09 Papers](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ch) | `二次元いもす法` | `imos(_:height:width:)` |

### 3 章 二分探索

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A11 Binary Search 1](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_k) | `下限境界` | `bisectLeft(_:)` |
| [A12 Printer](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_l) | `答えで二分探索` | `partitioningIndex(where:)` |
| [A13 Close Pairs](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_m) | `しゃくとり法` | `pairUpperBounds(while:)` |
| [A14 Four Boxes](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_n) | `直積`、`下限境界` | `product(_:_:)`、`bisectLeft(_:)` |
| [A15 Compression](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_o) | `座標圧縮` | `compressedRanks()` |
| [B11 Binary Search 2](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cj) | `下限境界` | `bisectLeft(_:)` |
| [B13 Supermarket 2](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cl) | `累積和`、`しゃくとり法` | `prefixSum()`、`pairUpperBounds(while:)` |
| [B14 Another Subset Sum](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cm) | `全部分集合`、`下限境界` | `allSubsets()`、`bisectLeft(_:)` |

### 4 章 動的計画法

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A20 LCS](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_t) | `最長共通部分列の長さ` | `lcsLength(_:)` |
| [A24 LIS](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_x) | `最長増加部分列長` | `lisLength()` |
| [B20 Edit Distance](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cs) | `編集距離` | `editDistance(to:)` |
| [B24 Many Boxes](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cw) | `最長増加部分列長` | `lisLength()` |

### 5 章 数学的問題

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A26 Prime Check](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_z) | `素数判定` | `isPrime` ※ |
| [A27 Calculate GCD](https://atcoder.jp/contests/tessoku-book/tasks/math_and_algorithm_o) | `最大公約数` | `gcd(_:_:)` |
| [A29 Power](https://atcoder.jp/contests/tessoku-book/tasks/math_and_algorithm_aq) | `繰り返し二乗法` | `pow_mod(_:_:_:)` |
| [A30 Combination](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ad) | `二項係数` | `Binomial(upTo:)` ※ |
| [A31 Divisors](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ae) | `包除原理` | `inclusionExclusion(_:)` |
| [B26 Output Prime Numbers](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cy) | `素数判定` | `isPrime` ※ |
| [B27 Calculate LCM](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cz) | `最小公倍数` | `lcm(_:_:)` |
| [B29 Power Hard](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_db) | `繰り返し二乗法` | `pow_mod(_:_:_:)` |
| [B30 Combination 2](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_dc) | `二項係数` | `Binomial(upTo:)` ※ |
| [B31 Divisors Hard](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_dd) | `包除原理` | `inclusionExclusion(_:)` |

### 6 章 考察テクニック

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A41 Tile Coloring](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ao) | `固定長スライド窓` | `windows(ofCount:)` |
| [A42 Soccer](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ap) | `直積` | `product(_:_:)` |
| [B42 Two Faced Cards](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_do) | `直積` | `product(_:_:)` |

### 7 章 ヒューリスティック

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A49 Heuristic 2](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_aw) | `上位` | `max(count:)` |

### 8 章 データ構造とクエリ処理

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A56 String Hash](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_bd) | `ローリングハッシュ` | `RollingHash(_:)` ※ |
| [A57 Doubling](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_be) | `ダブリング` | `doublingTable(levels:)` |
| [B54 Counting Same Values](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ea) | `頻度表` | `frequencies()` |
| [B56 Palindrome Queries](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ec) | `ローリングハッシュ` | `RollingHash(_:)` ※ |
| [B57 Calculator](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ed) | `ダブリング`、`桁和` | `doublingTable(levels:)`、`digitSum()` |

### 9 章 グラフアルゴリズム

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A61 Adjacent Vertices](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_bi) | `隣接リスト` | `adjacencyList(count:edges:directed:)` |
| [A62 Depth First Search](https://atcoder.jp/contests/tessoku-book/tasks/math_and_algorithm_am) | `隣接リスト` | `adjacencyList(count:edges:directed:)` |
| [A63 Shortest Path 1](https://atcoder.jp/contests/tessoku-book/tasks/math_and_algorithm_an) | `隣接リスト` | `adjacencyList(count:edges:directed:)` |
| [A64 Shortest Path 2](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_bl) | `ダイクストラ法` | `dijkstra(count:from:initial:infinity:_:)` ※ |
| [A67 MST (Minimum Spanning Tree)](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_bo) | `クラスカル法` | `kruskal(count:edges:endpoints:accept:)` ※ |
| [B64 Shortest Path with Restoration](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ek) | `ダイクストラ法` | `dijkstra(count:from:initial:infinity:_:)` ※ |
| [B67 Max MST](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_en) | `クラスカル法` | `kruskal(count:edges:endpoints:accept:)` ※ |

### 10 章 総合問題・力試し問題

| 問題 | 日本語名 | 英語名 |
|---|---|---|
| [A72 Tile Painting](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_bt) | `添字の組合せ`、`上位` | `indexCombinations(ofCount:)`、`max(count:)` |
| [A77 Yokan Party（★4）](https://atcoder.jp/contests/tessoku-book/tasks/typical90_a) | `答えで二分探索` | `partitioningIndex(where:)` |
| [C02 Two Balls](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ez) | `組合せ` | `combinations(ofCount:)` |
| [C03 Stock Queries](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_fa) | `累積和` | `prefixSum()` |
| [C04 Divisor Enumeration](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_fb) | `約数列挙` | `divisors()` |
| [C07 ALGO-MARKET](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_fe) | `累積和`、`上限境界` | `prefixSum()`、`bisectRight(_:)` |
