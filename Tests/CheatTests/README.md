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
| [A35 Game 4](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_ai) | `隣接ペア` | `adjacentPairs()` |
| [B26 Output Prime Numbers](https://atcoder.jp/contests/tessoku-book/tasks/tessoku_book_cy) | `素数列挙` | `primes(upTo:)` |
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

## ABC の問題別対応表

ABC300〜488 の全問題（A〜Ex/G）の公式解説を読み、想定解の手順を 2 つに分けました。「適用できているところ」は CheatTests の名前で書ける手順、「抽出できそうなところ」は今は名前がないが定型として切り出せそうな手順です。ABC316 は解説を取得できていないため欠番です。

`グループごとの最小最大値` は要素自身を比較します。色と重さのように分類する値と比較する値が別々に与えられる場合は右欄に残しました。右欄は検討候補です。同じ処理を複数の問題でほぼ同じように書き、毎回書き方を覚えておきたくないときに別名を付けます。

### ABC300

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A N-choice question](https://atcoder.jp/contests/abc300/tasks/abc300_a) | — | 線形探索 |
| [B Same Map in the RPG World](https://atcoder.jp/contests/abc300/tasks/abc300_b) | `直積`、`非負の剰余` | 二次元配列の巡回シフト |
| [C Cross](https://atcoder.jp/contests/abc300/tasks/abc300_c) | — | グリッドで一方向に続くマスの数 |
| [D AABCC](https://atcoder.jp/contests/abc300/tasks/abc300_d) | `素数列挙` | — |
| [E Dice Product 3](https://atcoder.jp/contests/abc300/tasks/abc300_e) | — | メモ化再帰、mod での確率（逆元） |
| [F More Holidays](https://atcoder.jp/contests/abc300/tasks/abc300_f) | `累積和`、`答えで二分探索` | 周期列の累積和 |
| [G P-smooth number](https://atcoder.jp/contests/abc300/tasks/abc300_g) | `素数列挙` | 半分全列挙、2 列の積が N 以下の組の数 |
| [Ex Fibonacci: Revisited](https://atcoder.jp/contests/abc300/tasks/abc300_h) | — | 線形漸化式の第 N 項（Bostan–Mori） |

### ABC301

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Overall Winner](https://atcoder.jp/contests/abc301/tasks/abc301_a) | `出現回数` | — |
| [B Fill the Gaps](https://atcoder.jp/contests/abc301/tasks/abc301_b) | `隣接ペア` | 両端を含む昇順・降順の範囲 |
| [C AtCoder Cards](https://atcoder.jp/contests/abc301/tasks/abc301_c) | `頻度表` | — |
| [D Bitmask](https://atcoder.jp/contests/abc301/tasks/abc301_d) | `二進数の桁列`（上限値） | — |
| [E Pac-Takahashi](https://atcoder.jp/contests/abc301/tasks/abc301_e) | `四近傍` | グリッド BFS、bitDP（巡回セールスマン） |
| [F Anti-DDoS](https://atcoder.jp/contests/abc301/tasks/abc301_f) | — | — |
| [G Worst Picture](https://atcoder.jp/contests/abc301/tasks/abc301_g) | — | 有理数の比較・辞書のキー |
| [Ex Difference of Distance](https://atcoder.jp/contests/abc301/tasks/abc301_h) | — | Union-Find、橋の列挙（lowlink） |

### ABC302

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Attack](https://atcoder.jp/contests/abc302/tasks/abc302_a) | `切り上げ除算` | — |
| [B Find snuke](https://atcoder.jp/contests/abc302/tasks/abc302_b) | `直積`、`八近傍` | グリッドの範囲内判定 |
| [C Almost Equal](https://atcoder.jp/contests/abc302/tasks/abc302_c) | `順列`、`隣接ペア` | 異なる文字の数（ハミング距離） |
| [D Impartial Gift](https://atcoder.jp/contests/abc302/tasks/abc302_d) | — | 2 つの昇順列を末尾から突き合わせる |
| [E Isolation](https://atcoder.jp/contests/abc302/tasks/abc302_e) | — | 隣接集合（Set の配列） |
| [F Merge Set](https://atcoder.jp/contests/abc302/tasks/abc302_f) | — | BFS（最短距離）、超頂点 |
| [G Sort from 1 to 4](https://atcoder.jp/contests/abc302/tasks/abc302_g) | `頻度表`、`順列` | — |
| [Ex Ball Collector](https://atcoder.jp/contests/abc302/tasks/abc302_h) | — | 巻き戻し可能な Union-Find |

### ABC303

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Similar String](https://atcoder.jp/contests/abc303/tasks/abc303_a) | — | 2 つの列の要素ごとの比較 |
| [B Discord](https://atcoder.jp/contests/abc303/tasks/abc303_b) | `組合せ`、`隣接ペア` | — |
| [C Dash](https://atcoder.jp/contests/abc303/tasks/abc303_c) | — | 座標の集合 |
| [D Shift vs. CapsLock](https://atcoder.jp/contests/abc303/tasks/abc303_d) | — | 状態数の少ない DP |
| [E A Gift From the Stars](https://atcoder.jp/contests/abc303/tasks/abc303_e) | `隣接リスト` | BFS（最短距離）、次数 |
| [F Damage over Time](https://atcoder.jp/contests/abc303/tasks/abc303_f) | `重複除去`、`答えで二分探索` | 等差数列の和 |
| [G Bags Game](https://atcoder.jp/contests/abc303/tasks/abc303_g) | `累積和` | スライド最小値 |
| [Ex Constrained Tree Degree](https://atcoder.jp/contests/abc303/tasks/abc303_h) | — | 形式的冪級数の累乗 |

### ABC304

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A First Player](https://atcoder.jp/contests/abc304/tasks/abc304_a) | `最小最大位置`、`巡回シフト` | — |
| [B Subscribers](https://atcoder.jp/contests/abc304/tasks/abc304_b) | — | 上位の桁だけ残して切り捨て |
| [C Virus](https://atcoder.jp/contests/abc304/tasks/abc304_c) | `添字の組合せ`、`隣接リスト` | BFS・DFS（連結判定）、Union-Find |
| [D A Piece of Cake](https://atcoder.jp/contests/abc304/tasks/abc304_d) | `下限境界`、`頻度表`、`最小最大値` | — |
| [E Good Graph](https://atcoder.jp/contests/abc304/tasks/abc304_e) | — | Union-Find（連結成分の代表）、順序を無視した組のキー |
| [F Shift Table](https://atcoder.jp/contests/abc304/tasks/abc304_f) | `約数列挙`、`繰り返し二乗法` | 約数についての包除（メビウス関数） |
| [G Max of Medians](https://atcoder.jp/contests/abc304/tasks/abc304_g) | `答えで二分探索` | 上位ビットから値を分ける |
| [Ex Constrained Topological Sort](https://atcoder.jp/contests/abc304/tasks/abc304_h) | — | トポロジカルソート、優先度付きキュー |

### ABC305

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Water Station](https://atcoder.jp/contests/abc305/tasks/abc305_a) | — | 最も近い倍数（四捨五入） |
| [B ABCDEFG](https://atcoder.jp/contests/abc305/tasks/abc305_b) | `累積和` | 文字を番号に変換 |
| [C Snuke the Cookie Picker](https://atcoder.jp/contests/abc305/tasks/abc305_c) | `最小最大値` | — |
| [D Sleep Log](https://atcoder.jp/contests/abc305/tasks/abc305_d) | `累積和`、`上限境界` | — |
| [E Art Gallery on Graph](https://atcoder.jp/contests/abc305/tasks/abc305_e) | `隣接リスト` | 多始点ダイクストラ |
| [F Dungeon Explore](https://atcoder.jp/contests/abc305/tasks/abc305_f) | — | DFS（訪問済みの管理） |
| [G Banned Substrings](https://atcoder.jp/contests/abc305/tasks/abc305_g) | — | 行列累乗 |
| [Ex Shojin](https://atcoder.jp/contests/abc305/tasks/abc305_h) | — | 比較関数によるソート、DP |

### ABC306

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Echo](https://atcoder.jp/contests/abc306/tasks/abc306_a) | — | 各要素を k 回繰り返す |
| [B Base 2](https://atcoder.jp/contests/abc306/tasks/abc306_b) | — | 2 進数の桁の列から値を作る |
| [C Centers](https://atcoder.jp/contests/abc306/tasks/abc306_c) | `出現位置表` | — |
| [D Poisonous Full-Course](https://atcoder.jp/contests/abc306/tasks/abc306_d) | — | 状態数の少ない DP |
| [E Best Performances](https://atcoder.jp/contests/abc306/tasks/abc306_e) | — | 上位 K 個の和（多重集合 2 つ） |
| [F Merge Sets](https://atcoder.jp/contests/abc306/tasks/abc306_f) | `座標圧縮` | Fenwick 木 |
| [G Return to 1](https://atcoder.jp/contests/abc306/tasks/abc306_g) | `最大公約数` | BFS（最短距離）、逆向きのグラフ |
| [Ex Balance Scale](https://atcoder.jp/contests/abc306/tasks/abc306_h) | `部分マスク列挙` | — |

### ABC307

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Weekly Records](https://atcoder.jp/contests/abc307/tasks/abc307_a) | `分割`、`総和` | — |
| [B racecar](https://atcoder.jp/contests/abc307/tasks/abc307_b) | `直積`、`回文判定` | — |
| [C Ideal Sheet](https://atcoder.jp/contests/abc307/tasks/abc307_c) | `直積` | グリッドの平行移動 |
| [D Mismatched Parentheses](https://atcoder.jp/contests/abc307/tasks/abc307_d) | — | 括弧対応のスタック |
| [E Distinct Adjacent](https://atcoder.jp/contests/abc307/tasks/abc307_e) | — | 状態数の少ない DP（円環） |
| [F Virus 2](https://atcoder.jp/contests/abc307/tasks/abc307_f) | — | 多始点ダイクストラ |
| [G Approximate Equalization](https://atcoder.jp/contests/abc307/tasks/abc307_g) | `累積和` | DP |
| [Ex Marquee](https://atcoder.jp/contests/abc307/tasks/abc307_h) | — | 畳み込み（FFT） |

### ABC308

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A New Scheme](https://atcoder.jp/contests/abc308/tasks/abc308_a) | — | 広義単調増加の判定 |
| [B Default Price](https://atcoder.jp/contests/abc308/tasks/abc308_b) | — | — |
| [C Standings](https://atcoder.jp/contests/abc308/tasks/abc308_c) | — | 分数の比較（交差乗算）、安定ソート |
| [D Snuke Maze](https://atcoder.jp/contests/abc308/tasks/abc308_d) | `四近傍` | グリッド BFS・DFS（到達判定） |
| [E MEX](https://atcoder.jp/contests/abc308/tasks/abc308_e) | `累積和` | mex |
| [F Vouchers](https://atcoder.jp/contests/abc308/tasks/abc308_f) | — | 優先度付きキュー（貪欲） |
| [G Minimum Xor Pair Query](https://atcoder.jp/contests/abc308/tasks/abc308_g) | — | 順序付き多重集合（前後の要素） |
| [Ex Make Q](https://atcoder.jp/contests/abc308/tasks/abc308_h) | — | ダイクストラ（最短路木） |

### ABC309

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Nine](https://atcoder.jp/contests/abc309/tasks/abc309_a) | — | — |
| [B Rotate](https://atcoder.jp/contests/abc309/tasks/abc309_b) | — | グリッド外周の回転 |
| [C Medicine](https://atcoder.jp/contests/abc309/tasks/abc309_c) | `累積和` | — |
| [D Add One Edge](https://atcoder.jp/contests/abc309/tasks/abc309_d) | `隣接リスト` | BFS（最短距離） |
| [E Family and Insurance](https://atcoder.jp/contests/abc309/tasks/abc309_e) | — | 親から子への木 DP |
| [F Box in Box](https://atcoder.jp/contests/abc309/tasks/abc309_f) | `座標圧縮` | セグメント木（区間最小） |
| [G Ban Permutation](https://atcoder.jp/contests/abc309/tasks/abc309_g) | — | bitDP |
| [Ex Simple Path Counting Problem](https://atcoder.jp/contests/abc309/tasks/abc309_h) | — | 畳み込み、多項式の累乗 |

### ABC310

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Order Something Else](https://atcoder.jp/contests/abc310/tasks/abc310_a) | — | — |
| [B Strictly Superior](https://atcoder.jp/contests/abc310/tasks/abc310_b) | `直積` | 部分集合判定 |
| [C Reversible](https://atcoder.jp/contests/abc310/tasks/abc310_c) | `重複除去` | 反転と元の小さい方で正規化 |
| [D Peaceful Teams](https://atcoder.jp/contests/abc310/tasks/abc310_d) | — | 集合分割の全列挙、bitDP |
| [E NAND repeatedly](https://atcoder.jp/contests/abc310/tasks/abc310_e) | — | 状態数の少ない DP |
| [F Make 10 Again](https://atcoder.jp/contests/abc310/tasks/abc310_f) | — | bitDP、mod での確率（逆元） |
| [G Takahashi And Pass-The-Ball Game](https://atcoder.jp/contests/abc310/tasks/abc310_g) | `ダブリング` | — |
| [Ex Negative Cost](https://atcoder.jp/contests/abc310/tasks/abc310_h) | — | DP |

### ABC311

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A First ABC](https://atcoder.jp/contests/abc311/tasks/abc311_a) | `初出位置` | — |
| [B Vacation Together](https://atcoder.jp/contests/abc311/tasks/abc311_b) | `転置`、`ランレングス圧縮` | — |
| [C Find it!](https://atcoder.jp/contests/abc311/tasks/abc311_c) | — | functional graph の閉路検出 |
| [D Grid Ice Floor](https://atcoder.jp/contests/abc311/tasks/abc311_d) | `四近傍` | グリッド BFS |
| [E Defect-free Squares](https://atcoder.jp/contests/abc311/tasks/abc311_e) | — | 最大正方形の DP |
| [F Yet Another Grid Task](https://atcoder.jp/contests/abc311/tasks/abc311_f) | `累積和` | DP |
| [G One More Grid Task](https://atcoder.jp/contests/abc311/tasks/abc311_g) | `二次元累積和` | 最大長方形（スタック） |
| [Ex Many Illumination Plans](https://atcoder.jp/contests/abc311/tasks/abc311_h) | — | 木 DP |

### ABC312

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Chord](https://atcoder.jp/contests/abc312/tasks/abc312_a) | — | 部分文字列判定 |
| [B TaK Code](https://atcoder.jp/contests/abc312/tasks/abc312_b) | `直積` | 部分グリッドの切り出し |
| [C Invisible Hand](https://atcoder.jp/contests/abc312/tasks/abc312_c) | `答えで二分探索`、`上限境界` | — |
| [D Count Bracket Sequences](https://atcoder.jp/contests/abc312/tasks/abc312_d) | — | 括弧列の DP |
| [E Tangency of Cuboids](https://atcoder.jp/contests/abc312/tasks/abc312_e) | — | 三次元配列への塗り、6 近傍 |
| [F Cans and Openers](https://atcoder.jp/contests/abc312/tasks/abc312_f) | `降順ソート`、`累積和` | 貪欲 |
| [G Avoid Straight Line](https://atcoder.jp/contests/abc312/tasks/abc312_g) | — | 部分木のサイズ |
| [Ex snukesnuke](https://atcoder.jp/contests/abc312/tasks/abc312_h) | — | Z-algorithm（最小周期） |

### ABC313

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A To Be Saikyo](https://atcoder.jp/contests/abc313/tasks/abc313_a) | — | — |
| [B Who is Saikyo?](https://atcoder.jp/contests/abc313/tasks/abc313_b) | `頻度表` | — |
| [C Approximate Equalization 2](https://atcoder.jp/contests/abc313/tasks/abc313_c) | `総和` | — |
| [D Odd or Even](https://atcoder.jp/contests/abc313/tasks/abc313_d) | — | インタラクティブ |
| [E Duplicate](https://atcoder.jp/contests/abc313/tasks/abc313_e) | `ランレングス圧縮`、`隣接ペア` | — |
| [F Flip Machines](https://atcoder.jp/contests/abc313/tasks/abc313_f) | — | bitDP、期待値 |
| [G Redistribution of Piles](https://atcoder.jp/contests/abc313/tasks/abc313_g) | — | 床関数の和 |
| [Ex Group Photo](https://atcoder.jp/contests/abc313/tasks/abc313_h) | — | 挿入 DP |

### ABC314

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 3.14](https://atcoder.jp/contests/abc314/tasks/abc314_a) | — | — |
| [B Roulette](https://atcoder.jp/contests/abc314/tasks/abc314_b) | — | — |
| [C Rotate Colored Subsequence](https://atcoder.jp/contests/abc314/tasks/abc314_c) | `出現位置表`、`巡回シフト` | — |
| [D LOWER](https://atcoder.jp/contests/abc314/tasks/abc314_d) | — | 最終更新時刻の管理 |
| [E Roulettes](https://atcoder.jp/contests/abc314/tasks/abc314_e) | — | 期待値 DP |
| [F A Certain Game](https://atcoder.jp/contests/abc314/tasks/abc314_f) | — | Union-Find、mod での確率（逆元） |
| [G Amulets](https://atcoder.jp/contests/abc314/tasks/abc314_g) | `答えで二分探索` | 上位 K 個の和（多重集合 2 つ） |
| [Ex Disk and Segments](https://atcoder.jp/contests/abc314/tasks/abc314_h) | — | 三分探索 |

### ABC315

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A tcdr](https://atcoder.jp/contests/abc315/tasks/abc315_a) | — | — |
| [B The Middle Day](https://atcoder.jp/contests/abc315/tasks/abc315_b) | `累積和` | — |
| [C Flavors](https://atcoder.jp/contests/abc315/tasks/abc315_c) | `上位` | 別の列をキーにしたグループごとの最大 |
| [D Magical Cookies](https://atcoder.jp/contests/abc315/tasks/abc315_d) | — | 行・列ごとの文字の個数 |
| [E Prerequisites](https://atcoder.jp/contests/abc315/tasks/abc315_e) | `隣接リスト` | BFS・DFS（到達判定）、トポロジカルソート |
| [F Shortcuts](https://atcoder.jp/contests/abc315/tasks/abc315_f) | — | DP |
| [G Ai + Bj + Ck = X (1 <= i, j, k <= N)](https://atcoder.jp/contests/abc315/tasks/abc315_g) | — | 拡張ユークリッドの互除法 |
| [Ex Typical Convolution Problem](https://atcoder.jp/contests/abc315/tasks/abc315_h) | — | オンライン畳み込み |

### ABC317

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Potions](https://atcoder.jp/contests/abc317/tasks/abc317_a) | — | 線形探索 |
| [B MissingNo.](https://atcoder.jp/contests/abc317/tasks/abc317_b) | `隣接差分` | — |
| [C Remembering the Days](https://atcoder.jp/contests/abc317/tasks/abc317_c) | — | DFS（全経路） |
| [D President](https://atcoder.jp/contests/abc317/tasks/abc317_d) | — | ナップサック DP |
| [E Avoid Eye Contact](https://atcoder.jp/contests/abc317/tasks/abc317_e) | `四近傍` | グリッド BFS |
| [F Nim](https://atcoder.jp/contests/abc317/tasks/abc317_f) | — | 桁 DP |
| [G Rearranging](https://atcoder.jp/contests/abc317/tasks/abc317_g) | — | 二部マッチング |
| [Ex Walk](https://atcoder.jp/contests/abc317/tasks/abc317_h) | — | DP、形式的冪級数 |

### ABC318

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Full Moon](https://atcoder.jp/contests/abc318/tasks/abc318_a) | `間引き` | — |
| [B Overlapping sheets](https://atcoder.jp/contests/abc318/tasks/abc318_b) | `直積` | — |
| [C Blue Spring](https://atcoder.jp/contests/abc318/tasks/abc318_c) | `降順ソート`、`分割`、`総和` | — |
| [D General Weighted Max Matching](https://atcoder.jp/contests/abc318/tasks/abc318_d) | — | bitDP |
| [E Sandwiches](https://atcoder.jp/contests/abc318/tasks/abc318_e) | — | 真ん中を固定して左右の個数を動かす |
| [F Octopus](https://atcoder.jp/contests/abc318/tasks/abc318_f) | — | 候補座標の列挙 |
| [G Typical Path Problem](https://atcoder.jp/contests/abc318/tasks/abc318_g) | — | 最大流 |
| [Ex Count Strong Test Cases](https://atcoder.jp/contests/abc318/tasks/abc318_h) | — | 形式的冪級数 |

### ABC319

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Legendary Players](https://atcoder.jp/contests/abc319/tasks/abc319_a) | — | — |
| [B Measure](https://atcoder.jp/contests/abc319/tasks/abc319_b) | — | — |
| [C False Hope](https://atcoder.jp/contests/abc319/tasks/abc319_c) | `順列` | — |
| [D Minimum Width](https://atcoder.jp/contests/abc319/tasks/abc319_d) | `答えで二分探索` | 貪欲に行を詰める |
| [E Bus Stops](https://atcoder.jp/contests/abc319/tasks/abc319_e) | `最小公倍数`、`切り上げ除算` | 周期での前計算 |
| [F Fighter Takahashi](https://atcoder.jp/contests/abc319/tasks/abc319_f) | — | bitDP、優先度付きキュー |
| [G Counting Shortest Paths](https://atcoder.jp/contests/abc319/tasks/abc319_g) | — | BFS（最短距離）、補グラフの BFS、最短経路の数え上げ |

### ABC320

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Leyland Number](https://atcoder.jp/contests/abc320/tasks/abc320_a) | — | 整数の累乗 |
| [B Longest Palindrome](https://atcoder.jp/contests/abc320/tasks/abc320_b) | `回文判定`、`全連続部分列` | — |
| [C Slot Strategy 2 (Easy)](https://atcoder.jp/contests/abc320/tasks/abc320_c) | `順列` | — |
| [D Relative Position](https://atcoder.jp/contests/abc320/tasks/abc320_d) | — | DFS（相対値の伝播） |
| [E Somen Nagashi](https://atcoder.jp/contests/abc320/tasks/abc320_e) | — | 優先度付きキュー（イベント処理）、順序付き集合 |
| [F Fuel Round Trip](https://atcoder.jp/contests/abc320/tasks/abc320_f) | — | DP |
| [G Slot Strategy 2 (Hard)](https://atcoder.jp/contests/abc320/tasks/abc320_g) | `答えで二分探索` | 二部マッチング |

### ABC321

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 321-like Checker](https://atcoder.jp/contests/abc321/tasks/abc321_a) | `十進数の桁列`、`隣接ペア` | — |
| [B Cutoff](https://atcoder.jp/contests/abc321/tasks/abc321_b) | `総和`、`最小最大値` | — |
| [C 321-like Searcher](https://atcoder.jp/contests/abc321/tasks/abc321_c) | `全部分集合` | — |
| [D Set Menu](https://atcoder.jp/contests/abc321/tasks/abc321_d) | `下限境界`、`累積和` | — |
| [E Complete Binary Tree](https://atcoder.jp/contests/abc321/tasks/abc321_e) | — | 完全二分木の親子番号 |
| [F #(subset sum = K) with Add and Erase](https://atcoder.jp/contests/abc321/tasks/abc321_f) | — | 部分和 DP（追加と削除） |
| [G Electric Circuit](https://atcoder.jp/contests/abc321/tasks/abc321_g) | `部分マスク列挙` | 期待値 mod（逆元） |

### ABC322

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A First ABC 2](https://atcoder.jp/contests/abc322/tasks/abc322_a) | — | 部分文字列の位置 |
| [B Prefix and Suffix](https://atcoder.jp/contests/abc322/tasks/abc322_b) | — | 接頭辞・接尾辞の判定 |
| [C Festival](https://atcoder.jp/contests/abc322/tasks/abc322_c) | `下限境界` | — |
| [D Polyomino](https://atcoder.jp/contests/abc322/tasks/abc322_d) | `直積`、`右90度回転` | グリッドの平行移動 |
| [E Product Development](https://atcoder.jp/contests/abc322/tasks/abc322_e) | — | DP（状態を上限で打ち切る） |
| [F Vacation Query](https://atcoder.jp/contests/abc322/tasks/abc322_f) | — | 遅延セグメント木 |
| [G Two Kinds of Base](https://atcoder.jp/contests/abc322/tasks/abc322_g) | `約数列挙` | — |

### ABC323

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Weak Beats](https://atcoder.jp/contests/abc323/tasks/abc323_a) | `間引き` | — |
| [B Round-Robin Tournament](https://atcoder.jp/contests/abc323/tasks/abc323_b) | `出現回数` | 複数キーでのソート |
| [C World Tour Finals](https://atcoder.jp/contests/abc323/tasks/abc323_c) | `総和`、`降順ソート` | 貪欲 |
| [D Merge Slimes](https://atcoder.jp/contests/abc323/tasks/abc323_d) | `二で割れるだけ割る`、`二進数の桁列`（個数） | — |
| [E Playlist](https://atcoder.jp/contests/abc323/tasks/abc323_e) | — | 確率 DP、mod での確率（逆元） |
| [F Push and Carry](https://atcoder.jp/contests/abc323/tasks/abc323_f) | — | マンハッタン距離 |
| [G Inversion of Tree](https://atcoder.jp/contests/abc323/tasks/abc323_g) | — | 行列木定理、行列式 |

### ABC324

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Same](https://atcoder.jp/contests/abc324/tasks/abc324_a) | `全要素一致判定` | — |
| [B 3-smooth Numbers](https://atcoder.jp/contests/abc324/tasks/abc324_b) | `二で割れるだけ割る` | 3 で割れるだけ割る |
| [C Error Correction](https://atcoder.jp/contests/abc324/tasks/abc324_c) | — | 先頭・末尾から一致する長さ |
| [D Square Permutation](https://atcoder.jp/contests/abc324/tasks/abc324_d) | `頻度表` | — |
| [E Joint Two Strings](https://atcoder.jp/contests/abc324/tasks/abc324_e) | `下限境界` | 部分列として含まれる接頭辞の長さ |
| [F Beautiful Path](https://atcoder.jp/contests/abc324/tasks/abc324_f) | `答えで二分探索` | DAG 上の最長路 DP |
| [G Generate Arrays](https://atcoder.jp/contests/abc324/tasks/abc324_g) | — | マージテクの逆、順序付き集合 |

### ABC325

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Takahashi san](https://atcoder.jp/contests/abc325/tasks/abc325_a) | — | — |
| [B World Meeting](https://atcoder.jp/contests/abc325/tasks/abc325_b) | `非負の剰余` | — |
| [C Sensors](https://atcoder.jp/contests/abc325/tasks/abc325_c) | `八近傍` | 連結成分の数（BFS・DFS） |
| [D Printing Machine](https://atcoder.jp/contests/abc325/tasks/abc325_d) | — | 優先度付きキュー（貪欲）、イベントのソート |
| [E Our clients, please wait a moment](https://atcoder.jp/contests/abc325/tasks/abc325_e) | `ダイクストラ法` ※ | — |
| [F Sensor Optimization Dilemma](https://atcoder.jp/contests/abc325/tasks/abc325_f) | `切り上げ除算` | DP |
| [G offence](https://atcoder.jp/contests/abc325/tasks/abc325_g) | — | 区間 DP |

### ABC326

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 2UP3DOWN](https://atcoder.jp/contests/abc326/tasks/abc326_a) | — | — |
| [B 326-like Numbers](https://atcoder.jp/contests/abc326/tasks/abc326_b) | `十進数の桁列` | — |
| [C Peak](https://atcoder.jp/contests/abc326/tasks/abc326_c) | `しゃくとり法`、`下限境界` | — |
| [D ABC Puzzle](https://atcoder.jp/contests/abc326/tasks/abc326_d) | `順列` | 枝刈り付きの全探索 |
| [E Revenge of "The Salary of AtCoder Inc."](https://atcoder.jp/contests/abc326/tasks/abc326_e) | `累積和` | mod での確率（逆元） |
| [F Robot Rotation](https://atcoder.jp/contests/abc326/tasks/abc326_f) | — | 半分全列挙 |
| [G Unlock Achievement](https://atcoder.jp/contests/abc326/tasks/abc326_g) | — | 最小カット（最大流） |

### ABC327

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A ab](https://atcoder.jp/contests/abc327/tasks/abc327_a) | `隣接ペア` | — |
| [B A^A](https://atcoder.jp/contests/abc327/tasks/abc327_b) | — | 整数の累乗（オーバーフロー判定） |
| [C Number Place](https://atcoder.jp/contests/abc327/tasks/abc327_c) | `転置` | ブロックへの分割、重複がないかの判定 |
| [D Good Tuple Problem](https://atcoder.jp/contests/abc327/tasks/abc327_d) | `隣接リスト` | 二部グラフ判定 |
| [E Maximize Rating](https://atcoder.jp/contests/abc327/tasks/abc327_e) | — | DP |
| [F Apples](https://atcoder.jp/contests/abc327/tasks/abc327_f) | — | 遅延セグメント木、平面走査 |
| [G Many Good Tuple Problems](https://atcoder.jp/contests/abc327/tasks/abc327_g) | `二項係数` ※ | 二部グラフの数え上げ DP |

### ABC328

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Not Too Hard](https://atcoder.jp/contests/abc328/tasks/abc328_a) | `総和` | — |
| [B 11/11](https://atcoder.jp/contests/abc328/tasks/abc328_b) | `十進数の桁列`、`全要素一致判定` | — |
| [C Consecutive](https://atcoder.jp/contests/abc328/tasks/abc328_c) | `隣接ペア`、`累積和` | — |
| [D Take ABC](https://atcoder.jp/contests/abc328/tasks/abc328_d) | — | スタック（末尾の一致で取り除く） |
| [E Modulo MST](https://atcoder.jp/contests/abc328/tasks/abc328_e) | `組合せ` | Union-Find |
| [F Good Set Query](https://atcoder.jp/contests/abc328/tasks/abc328_f) | — | 重み付き Union-Find |
| [G Cut and Reorder](https://atcoder.jp/contests/abc328/tasks/abc328_g) | — | bitDP |

### ABC329

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Spread](https://atcoder.jp/contests/abc329/tasks/abc329_a) | — | — |
| [B Next](https://atcoder.jp/contests/abc329/tasks/abc329_b) | `重複除去` | — |
| [C Count xxx](https://atcoder.jp/contests/abc329/tasks/abc329_c) | `ランレングス圧縮` | 別の列をキーにしたグループごとの最大 |
| [D Election Quick Report](https://atcoder.jp/contests/abc329/tasks/abc329_d) | — | 最大値を更新しながら走査 |
| [E Stamp](https://atcoder.jp/contests/abc329/tasks/abc329_e) | — | BFS（キューで更新を伝播） |
| [F Colored Ball](https://atcoder.jp/contests/abc329/tasks/abc329_f) | — | マージテク（小さい方を大きい方へ） |
| [G Delivery on Tree](https://atcoder.jp/contests/abc329/tasks/abc329_g) | — | 木 DP、最小共通祖先 |

### ABC330

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Counting Passes](https://atcoder.jp/contests/abc330/tasks/abc330_a) | `条件を満たす個数` | — |
| [B Minimize Abs 1](https://atcoder.jp/contests/abc330/tasks/abc330_b) | — | 範囲への丸め（clamp） |
| [C Minimize Abs 2](https://atcoder.jp/contests/abc330/tasks/abc330_c) | `整数平方根` | — |
| [D Counting Ls](https://atcoder.jp/contests/abc330/tasks/abc330_d) | — | 行・列ごとの個数 |
| [E Mex and Update](https://atcoder.jp/contests/abc330/tasks/abc330_e) | `頻度表` | mex、順序付き集合 |
| [F Minimize Bounding Square](https://atcoder.jp/contests/abc330/tasks/abc330_f) | `答えで二分探索` | — |
| [G Inversion Squared](https://atcoder.jp/contests/abc330/tasks/abc330_g) | — | 転倒数、Fenwick 木 |

### ABC331

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Tomorrow](https://atcoder.jp/contests/abc331/tasks/abc331_a) | — | — |
| [B Buy One Carton of Milk](https://atcoder.jp/contests/abc331/tasks/abc331_b) | `直積` | — |
| [C Sum of Numbers Greater Than Me](https://atcoder.jp/contests/abc331/tasks/abc331_c) | `累積和`、`上限境界` | — |
| [D Tile Pattern](https://atcoder.jp/contests/abc331/tasks/abc331_d) | `二次元累積和` | 周期グリッドの矩形和 |
| [E Set Meal](https://atcoder.jp/contests/abc331/tasks/abc331_e) | `降順ソート` | 優先度付きキュー |
| [F Palindrome Query](https://atcoder.jp/contests/abc331/tasks/abc331_f) | `ローリングハッシュ` ※ | セグメント木 |
| [G Collect Them All](https://atcoder.jp/contests/abc331/tasks/abc331_g) | `包除原理` | 形式的冪級数 |

### ABC332

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Online Shopping](https://atcoder.jp/contests/abc332/tasks/abc332_a) | `総和` | — |
| [B Glass and Mug](https://atcoder.jp/contests/abc332/tasks/abc332_b) | — | — |
| [C T-shirts](https://atcoder.jp/contests/abc332/tasks/abc332_c) | — | 区切り文字での分割 |
| [D Swapping Puzzle](https://atcoder.jp/contests/abc332/tasks/abc332_d) | `順列`、`転倒数` | — |
| [E Lucky bag](https://atcoder.jp/contests/abc332/tasks/abc332_e) | `部分マスク列挙` | — |
| [F Random Update Query](https://atcoder.jp/contests/abc332/tasks/abc332_f) | — | 遅延セグメント木、mod での確率（逆元） |
| [G Not Too Many Balls](https://atcoder.jp/contests/abc332/tasks/abc332_g) | — | 最小カット |

### ABC333

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Three Threes](https://atcoder.jp/contests/abc333/tasks/abc333_a) | — | 文字列の繰り返し |
| [B Pentagon](https://atcoder.jp/contests/abc333/tasks/abc333_b) | — | 文字を番号に変換 |
| [C Repunit Trio](https://atcoder.jp/contests/abc333/tasks/abc333_c) | `組合せ` | — |
| [D Erase Leaves](https://atcoder.jp/contests/abc333/tasks/abc333_d) | `隣接リスト` | Union-Find、部分木のサイズ |
| [E Takahashi Quest](https://atcoder.jp/contests/abc333/tasks/abc333_e) | — | スタック（種類ごと）、貪欲 |
| [F Bomb Game 2](https://atcoder.jp/contests/abc333/tasks/abc333_f) | — | 確率 DP、mod での確率（逆元） |
| [G Nearest Fraction](https://atcoder.jp/contests/abc333/tasks/abc333_g) | — | Stern–Brocot 木、連分数 |

### ABC334

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Christmas Present](https://atcoder.jp/contests/abc334/tasks/abc334_a) | — | — |
| [B Christmas Trees](https://atcoder.jp/contests/abc334/tasks/abc334_b) | `切り捨て除算` | — |
| [C Socks 2](https://atcoder.jp/contests/abc334/tasks/abc334_c) | `累積和` | 偶数・奇数で分けた貪欲 |
| [D Reindeer and Sleigh](https://atcoder.jp/contests/abc334/tasks/abc334_d) | `累積和`、`上限境界` | — |
| [E Christmas Color Grid 1](https://atcoder.jp/contests/abc334/tasks/abc334_e) | `四近傍` | 連結成分の番号付け、mod での期待値（逆元） |
| [F Christmas Present 2](https://atcoder.jp/contests/abc334/tasks/abc334_f) | — | スライド最小値、セグメント木 |
| [G Christmas Color Grid 2](https://atcoder.jp/contests/abc334/tasks/abc334_g) | `四近傍` | 関節点（lowlink） |

### ABC335

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 202<s>3</s>](https://atcoder.jp/contests/abc335/tasks/abc335_a) | — | — |
| [B Tetrahedral Number](https://atcoder.jp/contests/abc335/tasks/abc335_b) | `直積` | — |
| [C Loong Tracking](https://atcoder.jp/contests/abc335/tasks/abc335_c) | — | 両端キュー |
| [D Loong and Takahashi](https://atcoder.jp/contests/abc335/tasks/abc335_d) | — | 渦巻き状の走査 |
| [E Non-Decreasing Colorful Path](https://atcoder.jp/contests/abc335/tasks/abc335_e) | — | Union-Find（頂点の縮約）、値の昇順の DP |
| [F Hop Sugoroku](https://atcoder.jp/contests/abc335/tasks/abc335_f) | — | 平方分割 |
| [G Discrete Logarithm Problems](https://atcoder.jp/contests/abc335/tasks/abc335_g) | `素因数分解` | 位数 |

### ABC336

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Long Loong](https://atcoder.jp/contests/abc336/tasks/abc336_a) | — | 文字列の繰り返し |
| [B CTZ](https://atcoder.jp/contests/abc336/tasks/abc336_b) | — | 末尾の 0 ビットの数 |
| [C Even Digits](https://atcoder.jp/contests/abc336/tasks/abc336_c) | — | 基数変換 |
| [D Pyramid](https://atcoder.jp/contests/abc336/tasks/abc336_d) | — | 左右からの DP |
| [E Digit Sum Divisible](https://atcoder.jp/contests/abc336/tasks/abc336_e) | — | 桁 DP |
| [F Rotation Puzzle](https://atcoder.jp/contests/abc336/tasks/abc336_f) | — | 半分全列挙 |
| [G 16 Integers](https://atcoder.jp/contests/abc336/tasks/abc336_g) | — | オイラー路の数え上げ（BEST 定理） |

### ABC337

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Scoreboard](https://atcoder.jp/contests/abc337/tasks/abc337_a) | `総和` | — |
| [B Extended ABC](https://atcoder.jp/contests/abc337/tasks/abc337_b) | `ランレングス圧縮` | — |
| [C Lining Up 2](https://atcoder.jp/contests/abc337/tasks/abc337_c) | — | 逆写像（次の要素の表） |
| [D Cheating Gomoku Narabe](https://atcoder.jp/contests/abc337/tasks/abc337_d) | `転置`、`累積和` | — |
| [E Bad Juice](https://atcoder.jp/contests/abc337/tasks/abc337_e) | `二進数の桁列` | インタラクティブ |
| [F Usual Color Ball Problems](https://atcoder.jp/contests/abc337/tasks/abc337_f) | `繰り返し`（2 周） | しゃくとり |
| [G Tree Inversion](https://atcoder.jp/contests/abc337/tasks/abc337_g) | — | Fenwick 木、オイラーツアー |

### ABC338

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Capitalized?](https://atcoder.jp/contests/abc338/tasks/abc338_a) | — | 大文字・小文字の判定 |
| [B Frequency](https://atcoder.jp/contests/abc338/tasks/abc338_b) | `頻度表` | 最頻値（同数なら最小） |
| [C Leftover Recipes](https://atcoder.jp/contests/abc338/tasks/abc338_c) | — | 片方を固定してもう片方を最大化 |
| [D Island Tour](https://atcoder.jp/contests/abc338/tasks/abc338_d) | `いもす法` | 円環上の区間加算 |
| [E Chords](https://atcoder.jp/contests/abc338/tasks/abc338_e) | — | 括弧対応のスタック |
| [F Negative Traveling Salesman](https://atcoder.jp/contests/abc338/tasks/abc338_f) | `ワーシャルフロイド法` | bitDP（巡回セールスマン） |
| [G evall](https://atcoder.jp/contests/abc338/tasks/abc338_g) | — | DP |

### ABC339

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A TLD](https://atcoder.jp/contests/abc339/tasks/abc339_a) | — | 最後の区切り文字以降 |
| [B Langton's Takahashi](https://atcoder.jp/contests/abc339/tasks/abc339_b) | `四近傍`、`非負の剰余` | — |
| [C Perfect Bus](https://atcoder.jp/contests/abc339/tasks/abc339_c) | `累積和`、`累積最小値` | — |
| [D Synchronized Players](https://atcoder.jp/contests/abc339/tasks/abc339_d) | `四近傍` | グリッド BFS（2 人分の状態） |
| [E Smooth Subsequence](https://atcoder.jp/contests/abc339/tasks/abc339_e) | — | セグメント木（区間最大） |
| [F Product Equality](https://atcoder.jp/contests/abc339/tasks/abc339_f) | `頻度表` | 大きな数の mod ハッシュ |
| [G Smaller Sum](https://atcoder.jp/contests/abc339/tasks/abc339_g) | — | マージソート木 |

### ABC340

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Arithmetic Progression](https://atcoder.jp/contests/abc340/tasks/abc340_a) | `間引き` | — |
| [B Append](https://atcoder.jp/contests/abc340/tasks/abc340_b) | — | — |
| [C Divide and Divide](https://atcoder.jp/contests/abc340/tasks/abc340_c) | — | メモ化再帰 |
| [D Super Takahashi Bros.](https://atcoder.jp/contests/abc340/tasks/abc340_d) | `ダイクストラ法` ※ | — |
| [E Mancala 2](https://atcoder.jp/contests/abc340/tasks/abc340_e) | — | 遅延セグメント木 |
| [F S = 1](https://atcoder.jp/contests/abc340/tasks/abc340_f) | `最大公約数` | 拡張ユークリッドの互除法 |
| [G Leaf Color](https://atcoder.jp/contests/abc340/tasks/abc340_g) | — | Auxiliary Tree、木 DP |

### ABC341

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Print 341](https://atcoder.jp/contests/abc341/tasks/abc341_a) | — | 文字列の繰り返し |
| [B Foreign Exchange](https://atcoder.jp/contests/abc341/tasks/abc341_b) | — | — |
| [C Takahashi Gets Lost](https://atcoder.jp/contests/abc341/tasks/abc341_c) | `直積` | 移動のシミュレーション |
| [D Only one of two](https://atcoder.jp/contests/abc341/tasks/abc341_d) | `最小公倍数`、`答えで二分探索` | — |
| [E Alternating String](https://atcoder.jp/contests/abc341/tasks/abc341_e) | `隣接ペア` | セグメント木 |
| [F Breakdown](https://atcoder.jp/contests/abc341/tasks/abc341_f) | — | ナップサック DP、重みの昇順の DP |
| [G Highest Ratio](https://atcoder.jp/contests/abc341/tasks/abc341_g) | `累積和` | 凸包 |

### ABC342

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Yay!](https://atcoder.jp/contests/abc342/tasks/abc342_a) | `頻度表` | — |
| [B Which is ahead?](https://atcoder.jp/contests/abc342/tasks/abc342_b) | `逆順列` | — |
| [C Many Replacement](https://atcoder.jp/contests/abc342/tasks/abc342_c) | — | 文字の置換表 |
| [D Square Pair](https://atcoder.jp/contests/abc342/tasks/abc342_d) | `頻度表` | 平方因子を取り除く |
| [E Last Train](https://atcoder.jp/contests/abc342/tasks/abc342_e) | — | ダイクストラ（逆向き、最大化） |
| [F Black Jack](https://atcoder.jp/contests/abc342/tasks/abc342_f) | `いもす法`、`累積和` | 確率 DP |
| [G Retroactive Range Chmax](https://atcoder.jp/contests/abc342/tasks/abc342_g) | — | セグメント木（区間ごとの多重集合） |

### ABC343

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Wrong Answer](https://atcoder.jp/contests/abc343/tasks/abc343_a) | — | — |
| [B Adjacency Matrix](https://atcoder.jp/contests/abc343/tasks/abc343_b) | — | 隣接行列から隣接リスト |
| [C 343](https://atcoder.jp/contests/abc343/tasks/abc343_c) | `回文判定` | — |
| [D Diversity of Scores](https://atcoder.jp/contests/abc343/tasks/abc343_d) | `頻度表` | 辞書から 0 になったキーを消す |
| [E 7x7x7](https://atcoder.jp/contests/abc343/tasks/abc343_e) | — | 区間の重なりの長さ |
| [F Second Largest Query](https://atcoder.jp/contests/abc343/tasks/abc343_f) | — | セグメント木 |
| [G Compress Strings](https://atcoder.jp/contests/abc343/tasks/abc343_g) | — | bitDP（巡回セールスマン）、文字列の重なり |

### ABC344

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Spoiler](https://atcoder.jp/contests/abc344/tasks/abc344_a) | — | 区切り文字での分割 |
| [B Delimiter](https://atcoder.jp/contests/abc344/tasks/abc344_b) | — | 番兵まで読む、逆順 |
| [C A+B+C](https://atcoder.jp/contests/abc344/tasks/abc344_c) | `直積` | — |
| [D String Bags](https://atcoder.jp/contests/abc344/tasks/abc344_d) | — | DP、接頭辞の一致 |
| [E Insert or Erase](https://atcoder.jp/contests/abc344/tasks/abc344_e) | — | 双方向リスト |
| [F Earn to Advance](https://atcoder.jp/contests/abc344/tasks/abc344_f) | — | グリッド DP |
| [G Points and Comparison](https://atcoder.jp/contests/abc344/tasks/abc344_g) | — | 偏角順のソートと隣接交換 |

### ABC345

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Leftrightarrow](https://atcoder.jp/contests/abc345/tasks/abc345_a) | — | — |
| [B Integer Division Returns](https://atcoder.jp/contests/abc345/tasks/abc345_b) | `切り上げ除算` | — |
| [C One Time Swap](https://atcoder.jp/contests/abc345/tasks/abc345_c) | `頻度表` | — |
| [D Tiling](https://atcoder.jp/contests/abc345/tasks/abc345_d) | `順列` | バックトラック |
| [E Colorful Subsequence](https://atcoder.jp/contests/abc345/tasks/abc345_e) | — | DP（上位 2 つを保持） |
| [F Many Lamps](https://atcoder.jp/contests/abc345/tasks/abc345_f) | — | 全域木（DFS 木）、葉から処理 |
| [G Sugoroku 5](https://atcoder.jp/contests/abc345/tasks/abc345_g) | — | 形式的冪級数 |

### ABC346

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Adjacent Product](https://atcoder.jp/contests/abc346/tasks/abc346_a) | `隣接ペア` | — |
| [B Piano](https://atcoder.jp/contests/abc346/tasks/abc346_b) | `繰り返し`、`固定長スライド窓` | — |
| [C Σ](https://atcoder.jp/contests/abc346/tasks/abc346_c) | `重複除去` | — |
| [D Gomamayo Sequence](https://atcoder.jp/contests/abc346/tasks/abc346_d) | `累積和` | 左右からの DP |
| [E Paint](https://atcoder.jp/contests/abc346/tasks/abc346_e) | — | 操作を逆順に処理 |
| [F SSttrriinngg in StringString](https://atcoder.jp/contests/abc346/tasks/abc346_f) | `答えで二分探索`、`出現位置表` | — |
| [G Alone](https://atcoder.jp/contests/abc346/tasks/abc346_g) | `初出位置`、`最終出現位置` | 長方形の和集合の面積（遅延セグメント木） |

### ABC347

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Divisible](https://atcoder.jp/contests/abc347/tasks/abc347_a) | — | — |
| [B Substring](https://atcoder.jp/contests/abc347/tasks/abc347_b) | `全連続部分列`、`重複除去` | — |
| [C Ideal Holidays](https://atcoder.jp/contests/abc347/tasks/abc347_c) | `非負の剰余`、`重複除去` | 円環上の隙間 |
| [D Popcount and XOR](https://atcoder.jp/contests/abc347/tasks/abc347_d) | — | popcount、ビットの構築 |
| [E Set Add Query](https://atcoder.jp/contests/abc347/tasks/abc347_e) | `累積和` | — |
| [F Non-overlapping Squares](https://atcoder.jp/contests/abc347/tasks/abc347_f) | `二次元累積和` | — |
| [G Grid Coloring 2](https://atcoder.jp/contests/abc347/tasks/abc347_g) | — | 最小カット（Project Selection） |

### ABC348

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Penalty Kick](https://atcoder.jp/contests/abc348/tasks/abc348_a) | — | — |
| [B Farthest Point](https://atcoder.jp/contests/abc348/tasks/abc348_b) | `直積` | — |
| [C Colorful Beans](https://atcoder.jp/contests/abc348/tasks/abc348_c) |  | 別の列をキーにしたグループごとの最小 |
| [D Medicines on Grid](https://atcoder.jp/contests/abc348/tasks/abc348_d) | `四近傍` | グリッド BFS |
| [E Minimize Sum of Distances](https://atcoder.jp/contests/abc348/tasks/abc348_e) | — | 全方位木 DP、木の重心 |
| [F Oddly Similar](https://atcoder.jp/contests/abc348/tasks/abc348_f) | — | bitset 高速化 |
| [G Max (Sum - Max)](https://atcoder.jp/contests/abc348/tasks/abc348_g) | — | 分割統治、凸な列の畳み込み |

### ABC349

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Zero Sum Game](https://atcoder.jp/contests/abc349/tasks/abc349_a) | `総和` | — |
| [B Commencement](https://atcoder.jp/contests/abc349/tasks/abc349_b) | `頻度表` | — |
| [C Airport Code](https://atcoder.jp/contests/abc349/tasks/abc349_c) | — | 部分列判定 |
| [D Divide Interval](https://atcoder.jp/contests/abc349/tasks/abc349_d) | — | 2 のべきで揃った区間への分割 |
| [E Weighted Tic-Tac-Toe](https://atcoder.jp/contests/abc349/tasks/abc349_e) | — | ゲーム木の探索（メモ化） |
| [F Subsequence LCM](https://atcoder.jp/contests/abc349/tasks/abc349_f) | `素因数分解` | bitDP（OR の個数） |
| [G Palindrome Construction](https://atcoder.jp/contests/abc349/tasks/abc349_g) | — | Manacher、Union-Find |

### ABC350

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Past ABCs](https://atcoder.jp/contests/abc350/tasks/abc350_a) | — | — |
| [B Dentist Aoki](https://atcoder.jp/contests/abc350/tasks/abc350_b) | `総和` | — |
| [C Sort](https://atcoder.jp/contests/abc350/tasks/abc350_c) | `逆順列`（初期化） | 交換のたびに位置を更新 |
| [D New Friends](https://atcoder.jp/contests/abc350/tasks/abc350_d) | — | Union-Find（連結成分のサイズ） |
| [E Toward 0](https://atcoder.jp/contests/abc350/tasks/abc350_e) | — | メモ化再帰、期待値 |
| [F Transpose](https://atcoder.jp/contests/abc350/tasks/abc350_f) | — | 括弧対応のスタック、再帰 |
| [G Mediator](https://atcoder.jp/contests/abc350/tasks/abc350_g) | — | 平方分割 |

### ABC351

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A The bottom of the ninth](https://atcoder.jp/contests/abc351/tasks/abc351_a) | `総和` | — |
| [B Spot the Difference](https://atcoder.jp/contests/abc351/tasks/abc351_b) | `直積` | — |
| [C Merge the balls](https://atcoder.jp/contests/abc351/tasks/abc351_c) | — | スタック（末尾の一致で合体） |
| [D Grid and Magnet](https://atcoder.jp/contests/abc351/tasks/abc351_d) | `四近傍` | グリッド BFS・DFS（連結成分のサイズ） |
| [E Jump Distance Sum](https://atcoder.jp/contests/abc351/tasks/abc351_e) | `累積和` | 45 度回転、ペアの差の絶対値の和 |
| [F Double Sum](https://atcoder.jp/contests/abc351/tasks/abc351_f) | `座標圧縮` | Fenwick 木、平面走査 |
| [G Hash on Tree](https://atcoder.jp/contests/abc351/tasks/abc351_g) | — | Static top tree |

### ABC352

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A AtCoder Line](https://atcoder.jp/contests/abc352/tasks/abc352_a) | — | — |
| [B Typing](https://atcoder.jp/contests/abc352/tasks/abc352_b) | — | 部分列のマッチ位置 |
| [C Standing On The Shoulders](https://atcoder.jp/contests/abc352/tasks/abc352_c) | `総和` | — |
| [D Permutation Subsequence](https://atcoder.jp/contests/abc352/tasks/abc352_d) | `逆順列` | スライド最大・最小 |
| [E Clique Connect](https://atcoder.jp/contests/abc352/tasks/abc352_e) | `クラスカル法` ※ | — |
| [F Estimate Order](https://atcoder.jp/contests/abc352/tasks/abc352_f) | — | 重み付きの連結成分、bitDP |
| [G Socks 3](https://atcoder.jp/contests/abc352/tasks/abc352_g) | `二項係数` ※ | 分割統治の多項式積 |

### ABC353

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Buildings](https://atcoder.jp/contests/abc353/tasks/abc353_a) | — | 線形探索 |
| [B AtCoder Amusement Park](https://atcoder.jp/contests/abc353/tasks/abc353_b) | — | — |
| [C Sigma Problem](https://atcoder.jp/contests/abc353/tasks/abc353_c) | `総和`、`下限境界` | 和が閾値以上のペアの数 |
| [D Another Sigma Problem](https://atcoder.jp/contests/abc353/tasks/abc353_d) | `累積和` | 10 進数の桁数 |
| [E Yet Another Sigma Problem](https://atcoder.jp/contests/abc353/tasks/abc353_e) | — | Trie |
| [F Tile Distance](https://atcoder.jp/contests/abc353/tasks/abc353_f) | — | 候補の全列挙 |
| [G Merchant Takahashi](https://atcoder.jp/contests/abc353/tasks/abc353_g) | — | セグメント木（区間最大） |

### ABC354

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Exponential Plant](https://atcoder.jp/contests/abc354/tasks/abc354_a) | — | — |
| [B AtCoder Janken 2](https://atcoder.jp/contests/abc354/tasks/abc354_b) | `総和` | — |
| [C AtCoder Magics](https://atcoder.jp/contests/abc354/tasks/abc354_c) | `累積最大値` | 1 キーでソートして走査 |
| [D AtCoder Wallpaper](https://atcoder.jp/contests/abc354/tasks/abc354_d) | `切り捨て除算` | 周期グリッドの矩形和 |
| [E Remove Pairs](https://atcoder.jp/contests/abc354/tasks/abc354_e) | `添字の組合せ` | bitDP（ゲーム） |
| [F Useless for LIS](https://atcoder.jp/contests/abc354/tasks/abc354_f) | `最長増加部分列長` | LIS（各位置を通る長さ） |
| [G Select Strings](https://atcoder.jp/contests/abc354/tasks/abc354_g) | — | Dilworth の定理、最大流 |

### ABC355

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Who Ate the Cake?](https://atcoder.jp/contests/abc355/tasks/abc355_a) | — | — |
| [B Piano 2](https://atcoder.jp/contests/abc355/tasks/abc355_b) | `隣接ペア` | — |
| [C Bingo 2](https://atcoder.jp/contests/abc355/tasks/abc355_c) | — | 行・列・対角線ごとの個数 |
| [D Intersecting Intervals](https://atcoder.jp/contests/abc355/tasks/abc355_d) | `しゃくとり法` | 共通部分を持たない区間の組 |
| [E Guess the Sum](https://atcoder.jp/contests/abc355/tasks/abc355_e) | — | BFS（最短路）、インタラクティブ |
| [F MST Query](https://atcoder.jp/contests/abc355/tasks/abc355_f) | — | Union-Find（重みごと） |
| [G Baseball](https://atcoder.jp/contests/abc355/tasks/abc355_g) | — | Alien DP、Monge |

### ABC356

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Subsegment Reverse](https://atcoder.jp/contests/abc356/tasks/abc356_a) | — | 部分列の反転 |
| [B Nutrients](https://atcoder.jp/contests/abc356/tasks/abc356_b) | `転置`、`総和` | — |
| [C Keys](https://atcoder.jp/contests/abc356/tasks/abc356_c) | `全部分集合` | — |
| [D Masked Popcount](https://atcoder.jp/contests/abc356/tasks/abc356_d) | — | ビットごとの 1 の個数（0〜N） |
| [E Max/Min](https://atcoder.jp/contests/abc356/tasks/abc356_e) | `累積和` | 調和級数の列挙 |
| [F Distance Component Size Query](https://atcoder.jp/contests/abc356/tasks/abc356_f) | — | 順序付き集合、セグメント木上の二分探索 |
| [G Freestyle](https://atcoder.jp/contests/abc356/tasks/abc356_g) | — | 凸包 |

### ABC357

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Sanitize Hands](https://atcoder.jp/contests/abc357/tasks/abc357_a) | `累積和`、`上限境界` | — |
| [B Uppercase and Lowercase](https://atcoder.jp/contests/abc357/tasks/abc357_b) | `条件を満たす個数` | 大文字・小文字の変換 |
| [C Sierpinski carpet](https://atcoder.jp/contests/abc357/tasks/abc357_c) | `直積` | 再帰的な図形の構成 |
| [D 88888888](https://atcoder.jp/contests/abc357/tasks/abc357_d) | `繰り返し二乗法` | 等比級数の和、mod での逆元 |
| [E Reachability in Functional Graph](https://atcoder.jp/contests/abc357/tasks/abc357_e) | — | functional graph の閉路検出 |
| [F Two Sequence Queries](https://atcoder.jp/contests/abc357/tasks/abc357_f) | — | 遅延セグメント木 |
| [G Stair-like Grid](https://atcoder.jp/contests/abc357/tasks/abc357_g) | `二項係数` ※ | 障害物ありの格子路の数え上げ |

### ABC358

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Welcome to AtCoder Land](https://atcoder.jp/contests/abc358/tasks/abc358_a) | — | — |
| [B Ticket Counter](https://atcoder.jp/contests/abc358/tasks/abc358_b) | — | — |
| [C Popcorn](https://atcoder.jp/contests/abc358/tasks/abc358_c) | `全部分集合` | — |
| [D Souvenirs](https://atcoder.jp/contests/abc358/tasks/abc358_d) | `下限境界` | 順序付き多重集合 |
| [E Alphabet Tiles](https://atcoder.jp/contests/abc358/tasks/abc358_e) | `二項係数` ※ | DP |
| [F Easiest Maze](https://atcoder.jp/contests/abc358/tasks/abc358_f) | — | 市松模様の偶奇 |
| [G AtCoder Tour](https://atcoder.jp/contests/abc358/tasks/abc358_g) | — | DP（ステップ数を上限で打ち切る） |

### ABC359

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Count Takahashi](https://atcoder.jp/contests/abc359/tasks/abc359_a) | `出現回数` | — |
| [B Couples](https://atcoder.jp/contests/abc359/tasks/abc359_b) | — | i と i+2 の比較 |
| [C Tile Distance 2](https://atcoder.jp/contests/abc359/tasks/abc359_c) | — | — |
| [D Avoid K Palindrome](https://atcoder.jp/contests/abc359/tasks/abc359_d) | `回文判定` | bitDP（末尾 K−1 文字） |
| [E Water Tank](https://atcoder.jp/contests/abc359/tasks/abc359_e) | — | 単調スタック |
| [F Tree Degree Optimization](https://atcoder.jp/contests/abc359/tasks/abc359_f) | — | 優先度付きキュー（貪欲） |
| [G Sum of Tree Distance](https://atcoder.jp/contests/abc359/tasks/abc359_g) | — | 重心分解 |

### ABC360

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A A Healthy Breakfast](https://atcoder.jp/contests/abc360/tasks/abc360_a) | `初出位置` | — |
| [B Vertical Reading](https://atcoder.jp/contests/abc360/tasks/abc360_b) | `分割`、`転置` | — |
| [C Move It](https://atcoder.jp/contests/abc360/tasks/abc360_c) | `総和` | 別の列をキーにしたグループごとの最大 |
| [D Ghost Ants](https://atcoder.jp/contests/abc360/tasks/abc360_d) | `しゃくとり法`、`二分割` | — |
| [E Random Swaps of Balls](https://atcoder.jp/contests/abc360/tasks/abc360_e) | `繰り返し二乗法` | mod での確率（逆元） |
| [F InterSections](https://atcoder.jp/contests/abc360/tasks/abc360_f) | `座標圧縮` | 遅延セグメント木、平面走査 |
| [G Suitable Edit for LIS](https://atcoder.jp/contests/abc360/tasks/abc360_g) | `最長増加部分列長` | LIS（前後から） |

### ABC361

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Insert](https://atcoder.jp/contests/abc361/tasks/abc361_a) | — | 配列への挿入 |
| [B Intersection of Cuboids](https://atcoder.jp/contests/abc361/tasks/abc361_b) | — | 区間の重なり判定 |
| [C Make Them Narrow](https://atcoder.jp/contests/abc361/tasks/abc361_c) | `固定長スライド窓` | — |
| [D Go Stone Puzzle](https://atcoder.jp/contests/abc361/tasks/abc361_d) | — | 状態の BFS |
| [E Tree and Hamilton Path 2](https://atcoder.jp/contests/abc361/tasks/abc361_e) | `隣接リスト` | 木の直径 |
| [F x = a^b](https://atcoder.jp/contests/abc361/tasks/abc361_f) | — | 整数の k 乗根、べき乗数の列挙 |
| [G Go Territory](https://atcoder.jp/contests/abc361/tasks/abc361_g) | — | グリッドの外側からの BFS |

### ABC362

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Buy a Pen](https://atcoder.jp/contests/abc362/tasks/abc362_a) | — | — |
| [B Right Triangle](https://atcoder.jp/contests/abc362/tasks/abc362_b) | — | 2 点間の距離の 2 乗 |
| [C Sum = 0](https://atcoder.jp/contests/abc362/tasks/abc362_c) | `総和` | 貪欲に範囲内で調整 |
| [D Shortest Path 3](https://atcoder.jp/contests/abc362/tasks/abc362_d) | `ダイクストラ法` ※ | 頂点の重みを辺に移す |
| [E Count Arithmetic Subsequences](https://atcoder.jp/contests/abc362/tasks/abc362_e) | — | DP（公差ごと） |
| [F Perfect Matching on a Tree](https://atcoder.jp/contests/abc362/tasks/abc362_f) | — | 木の重心、DFS 順 |
| [G Count Substring Query](https://atcoder.jp/contests/abc362/tasks/abc362_g) | — | 接尾辞配列 |

### ABC363

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Piling Up](https://atcoder.jp/contests/abc363/tasks/abc363_a) | — | — |
| [B Japanese Cursed Doll](https://atcoder.jp/contests/abc363/tasks/abc363_b) | — | — |
| [C Avoid K Palindrome 2](https://atcoder.jp/contests/abc363/tasks/abc363_c) | `重複を除いた順列`、`回文判定` | すべての長さ K の連続部分列 |
| [D Palindromic Number](https://atcoder.jp/contests/abc363/tasks/abc363_d) | — | N 番目の回文数 |
| [E Sinking Land](https://atcoder.jp/contests/abc363/tasks/abc363_e) | `四近傍` | 時刻ごとのバケツキュー |
| [F Palindromic Expression](https://atcoder.jp/contests/abc363/tasks/abc363_f) | `約数列挙` | メモ化再帰、数の反転 |
| [G Dynamic Scheduling](https://atcoder.jp/contests/abc363/tasks/abc363_g) | — | セグメント木分割統治、最小費用流 |

### ABC364

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Glutton Takahashi](https://atcoder.jp/contests/abc364/tasks/abc364_a) | `隣接ペア` | — |
| [B Grid Walk](https://atcoder.jp/contests/abc364/tasks/abc364_b) | `四近傍` | 移動のシミュレーション |
| [C Minimum Glutton](https://atcoder.jp/contests/abc364/tasks/abc364_c) | `降順ソート`、`累積和` | — |
| [D K-th Nearest](https://atcoder.jp/contests/abc364/tasks/abc364_d) | `答えで二分探索`、`下限境界`、`上限境界` | — |
| [E Maximum Glutton](https://atcoder.jp/contests/abc364/tasks/abc364_e) | — | DP（キーと値を入れ替える） |
| [F Range Connect MST](https://atcoder.jp/contests/abc364/tasks/abc364_f) | — | 順序付き集合、クラスカル風の貪欲 |
| [G Last Major City](https://atcoder.jp/contests/abc364/tasks/abc364_g) | — | 最小シュタイナー木（bitDP＋ダイクストラ） |

### ABC365

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Leap Year](https://atcoder.jp/contests/abc365/tasks/abc365_a) | — | — |
| [B Second Best](https://atcoder.jp/contests/abc365/tasks/abc365_b) | `上位` | — |
| [C Transportation Expenses](https://atcoder.jp/contests/abc365/tasks/abc365_c) | `答えで二分探索`、`総和` | — |
| [D AtCoder Janken 3](https://atcoder.jp/contests/abc365/tasks/abc365_d) | — | 状態数の少ない DP |
| [E Xor Sigma Problem](https://atcoder.jp/contests/abc365/tasks/abc365_e) | `累積XOR` | ビットごとに分ける |
| [F Takahashi on Grid](https://atcoder.jp/contests/abc365/tasks/abc365_f) | — | セグメント木（関数の合成） |
| [G AtCoder Office](https://atcoder.jp/contests/abc365/tasks/abc365_g) | — | 平方分割 |

### ABC366

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Election 2](https://atcoder.jp/contests/abc366/tasks/abc366_a) | `切り上げ除算` | — |
| [B Vertical Writing](https://atcoder.jp/contests/abc366/tasks/abc366_b) | `転置` | 末尾の文字を取り除く |
| [C Balls and Bag Query](https://atcoder.jp/contests/abc366/tasks/abc366_c) | `頻度表` | 辞書から 0 になったキーを消す |
| [D Cuboid Sum Query](https://atcoder.jp/contests/abc366/tasks/abc366_d) | `三次元累積和` | — |
| [E Manhattan Multifocal Ellipse](https://atcoder.jp/contests/abc366/tasks/abc366_e) | `しゃくとり法` | 差の絶対値の和を全座標で求める |
| [F Maximum Composition](https://atcoder.jp/contests/abc366/tasks/abc366_f) | — | 比較関数によるソート、DP |
| [G XOR Neighbors](https://atcoder.jp/contests/abc366/tasks/abc366_g) | — | GF(2) の掃き出し法 |

### ABC367

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Shout Everyday](https://atcoder.jp/contests/abc367/tasks/abc367_a) | — | — |
| [B Cut .0](https://atcoder.jp/contests/abc367/tasks/abc367_b) | — | 末尾の文字を取り除く |
| [C Enumerate Sequences](https://atcoder.jp/contests/abc367/tasks/abc367_c) | `直積` | — |
| [D Pedometer](https://atcoder.jp/contests/abc367/tasks/abc367_d) | `繰り返し`（2 周）、`累積和`、`非負の剰余` | 頻度表を動かしながら数える |
| [E Permute K times](https://atcoder.jp/contests/abc367/tasks/abc367_e) | `ダブリング` | — |
| [F Rearrange Query](https://atcoder.jp/contests/abc367/tasks/abc367_f) | `累積和` | Zobrist hash |
| [G Sum of (XOR^K or 0)](https://atcoder.jp/contests/abc367/tasks/abc367_g) | — | アダマール変換 |

### ABC368

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Cut](https://atcoder.jp/contests/abc368/tasks/abc368_a) | `巡回シフト` | — |
| [B Decrease 2 max elements](https://atcoder.jp/contests/abc368/tasks/abc368_b) | — | 降順ソートのシミュレーション |
| [C Triple Attack](https://atcoder.jp/contests/abc368/tasks/abc368_c) | `切り捨て除算` | 周期をまとめて進める |
| [D Minimum Steiner Tree](https://atcoder.jp/contests/abc368/tasks/abc368_d) | `隣接リスト` | 葉から削る（次数の管理） |
| [E Train Delay](https://atcoder.jp/contests/abc368/tasks/abc368_e) | — | イベントのソート（到着を先に） |
| [F Dividing Game](https://atcoder.jp/contests/abc368/tasks/abc368_f) | `素因数分解` | Grundy 数、Nim |
| [G Add and Multiply Queries](https://atcoder.jp/contests/abc368/tasks/abc368_g) | — | セグメント木、Fenwick 木 |

### ABC369

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 369](https://atcoder.jp/contests/abc369/tasks/abc369_a) | — | — |
| [B Piano 3](https://atcoder.jp/contests/abc369/tasks/abc369_b) | — | — |
| [C Count Arithmetic Subarrays](https://atcoder.jp/contests/abc369/tasks/abc369_c) | `隣接差分`、`ランレングス圧縮` | — |
| [D Bonus EXP](https://atcoder.jp/contests/abc369/tasks/abc369_d) | — | 状態数の少ない DP |
| [E Sightseeing Tour](https://atcoder.jp/contests/abc369/tasks/abc369_e) | `ワーシャルフロイド法`、`順列`、`全部分集合` | — |
| [F Gather Coins](https://atcoder.jp/contests/abc369/tasks/abc369_f) | — | LIS（経路復元つき） |
| [G As far as possible](https://atcoder.jp/contests/abc369/tasks/abc369_g) | — | 木 DP、上位 K 個の和 |

### ABC370

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Raise Both Hands](https://atcoder.jp/contests/abc370/tasks/abc370_a) | — | — |
| [B Binary Alchemy](https://atcoder.jp/contests/abc370/tasks/abc370_b) | — | — |
| [C Word Ladder](https://atcoder.jp/contests/abc370/tasks/abc370_c) | — | — |
| [D Cross Explosion](https://atcoder.jp/contests/abc370/tasks/abc370_d) | — | 行・列ごとの順序付き集合 |
| [E Avoid K Partition](https://atcoder.jp/contests/abc370/tasks/abc370_e) | `累積和` | DP（和ごとの辞書） |
| [F Cake Division](https://atcoder.jp/contests/abc370/tasks/abc370_f) | `繰り返し`（2 周）、`答えで二分探索`、`ダブリング`、`しゃくとり法` | — |
| [G Divisible by 3](https://atcoder.jp/contests/abc370/tasks/abc370_g) | — | 乗法的関数の prefix sum |

### ABC371

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Jiro](https://atcoder.jp/contests/abc371/tasks/abc371_a) | — | — |
| [B Taro](https://atcoder.jp/contests/abc371/tasks/abc371_b) | — | — |
| [C Make Isomorphic](https://atcoder.jp/contests/abc371/tasks/abc371_c) | `順列` | — |
| [D 1D Country](https://atcoder.jp/contests/abc371/tasks/abc371_d) | `累積和`、`下限境界`、`上限境界` | — |
| [E I Hate Sigma Problems](https://atcoder.jp/contests/abc371/tasks/abc371_e) | `出現位置表` | 余事象で数える |
| [F Takahashi in Narrow Road](https://atcoder.jp/contests/abc371/tasks/abc371_f) | — | 遅延セグメント木 |
| [G Lexicographically Smallest Permutation](https://atcoder.jp/contests/abc371/tasks/abc371_g) | `最小公倍数` | 置換のサイクル分解 |

### ABC372

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A delete .](https://atcoder.jp/contests/abc372/tasks/abc372_a) | — | — |
| [B 3^A](https://atcoder.jp/contests/abc372/tasks/abc372_b) | — | 基数変換 |
| [C Count ABC Again](https://atcoder.jp/contests/abc372/tasks/abc372_c) | — | 部分文字列の出現数を差分で更新 |
| [D Buildings](https://atcoder.jp/contests/abc372/tasks/abc372_d) | — | 単調スタック |
| [E K-th Largest Connected Components](https://atcoder.jp/contests/abc372/tasks/abc372_e) | — | Union-Find（連結成分ごとの上位 K 個） |
| [F Teleporting Takahashi 2](https://atcoder.jp/contests/abc372/tasks/abc372_f) | — | 配列を使い回す DP |
| [G Ax + By < C](https://atcoder.jp/contests/abc372/tasks/abc372_g) | — | 直線の下側の包絡、床関数の和 |

### ABC373

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A September](https://atcoder.jp/contests/abc373/tasks/abc373_a) | `条件を満たす個数` | — |
| [B 1D Keyboard](https://atcoder.jp/contests/abc373/tasks/abc373_b) | — | 文字から位置への表 |
| [C Max Ai+Bj](https://atcoder.jp/contests/abc373/tasks/abc373_c) | — | — |
| [D Hidden Weights](https://atcoder.jp/contests/abc373/tasks/abc373_d) | — | DFS（相対値の伝播） |
| [E How to Win the Election](https://atcoder.jp/contests/abc373/tasks/abc373_e) | `答えで二分探索`、`累積和` | — |
| [F Knapsack with Diminishing Values](https://atcoder.jp/contests/abc373/tasks/abc373_f) | — | ナップサック DP、優先度付きキュー |
| [G No Cross Matching](https://atcoder.jp/contests/abc373/tasks/abc373_g) | — | 最小重み完全マッチング |

### ABC374

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Takahashi san 2](https://atcoder.jp/contests/abc374/tasks/abc374_a) | — | — |
| [B Unvarnished Report](https://atcoder.jp/contests/abc374/tasks/abc374_b) | — | 線形探索 |
| [C Separated Lunch](https://atcoder.jp/contests/abc374/tasks/abc374_c) | `全部分集合/ビット全探索` | — |
| [D Laser Marking](https://atcoder.jp/contests/abc374/tasks/abc374_d) | `順列`、`全部分集合/ビット全探索` | — |
| [E Sensor Optimization Dilemma 2](https://atcoder.jp/contests/abc374/tasks/abc374_e) | `答えで二分探索` | — |
| [F Shipping](https://atcoder.jp/contests/abc374/tasks/abc374_f) | — | 状態数の少ない DP |
| [G Only One Product Name](https://atcoder.jp/contests/abc374/tasks/abc374_g) | — | 強連結成分分解、二部マッチング |

### ABC375

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Seats](https://atcoder.jp/contests/abc375/tasks/abc375_a) | `固定長スライド窓` | — |
| [B Traveling Takahashi Problem](https://atcoder.jp/contests/abc375/tasks/abc375_b) | `隣接ペア` | — |
| [C Spiral Rotation](https://atcoder.jp/contests/abc375/tasks/abc375_c) | `右90度回転`（回転後の盤面を用意） | 層ごとに回転回数を選ぶ |
| [D ABA](https://atcoder.jp/contests/abc375/tasks/abc375_d) | `累積和`、`頻度表` | — |
| [E 3 Team Division](https://atcoder.jp/contests/abc375/tasks/abc375_e) | — | ナップサック DP |
| [F Road Blocked](https://atcoder.jp/contests/abc375/tasks/abc375_f) | `ワーシャルフロイド法`（初期計算） | クエリの逆順処理、辺追加時の距離更新 |
| [G Road Blocked 2](https://atcoder.jp/contests/abc375/tasks/abc375_g) | `ダイクストラ法` ※ | 橋の検出 |

### ABC376

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Candy Button](https://atcoder.jp/contests/abc376/tasks/abc376_a) | — | — |
| [B Hands on Ring (Easy)](https://atcoder.jp/contests/abc376/tasks/abc376_b) | — | — |
| [C Prepare Another Box](https://atcoder.jp/contests/abc376/tasks/abc376_c) | `答えで二分探索` | — |
| [D Cycle](https://atcoder.jp/contests/abc376/tasks/abc376_d) | — | BFS（最短距離） |
| [E Max × Sum](https://atcoder.jp/contests/abc376/tasks/abc376_e) | — | 優先度付きキュー（上位 K 個の和） |
| [F Hands on Ring (Hard)](https://atcoder.jp/contests/abc376/tasks/abc376_f) | — | 状態数の少ない DP |
| [G Treasure Hunting](https://atcoder.jp/contests/abc376/tasks/abc376_g) | — | Union-Find、優先度付きキュー（貪欲） |

### ABC377

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Rearranging ABC](https://atcoder.jp/contests/abc377/tasks/abc377_a) | `順列` | — |
| [B Avoid Rook Attack](https://atcoder.jp/contests/abc377/tasks/abc377_b) | — | 行・列ごとのフラグ |
| [C Avoid Knight Attack](https://atcoder.jp/contests/abc377/tasks/abc377_c) | `重複除去` | — |
| [D Many Segments 2](https://atcoder.jp/contests/abc377/tasks/abc377_d) | `累積最大値` | — |
| [E Permute K times 2](https://atcoder.jp/contests/abc377/tasks/abc377_e) | `繰り返し二乗法` | functional graph の閉路検出 |
| [F Avoid Queen Attack](https://atcoder.jp/contests/abc377/tasks/abc377_f) | `重複除去` | — |
| [G Edit to Match](https://atcoder.jp/contests/abc377/tasks/abc377_g) | — | Trie |

### ABC378

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Pairing](https://atcoder.jp/contests/abc378/tasks/abc378_a) | `頻度表` | — |
| [B Garbage Collection](https://atcoder.jp/contests/abc378/tasks/abc378_b) | `切り捨て除算`、`非負の剰余` | — |
| [C Repeating](https://atcoder.jp/contests/abc378/tasks/abc378_c) | — | 直前の出現位置 |
| [D Count Simple Paths](https://atcoder.jp/contests/abc378/tasks/abc378_d) | `四近傍` | DFS（経路の全列挙） |
| [E Mod Sigma Problem](https://atcoder.jp/contests/abc378/tasks/abc378_e) | `累積和`、`非負の剰余`、`転倒数` | — |
| [F Add One Edge 2](https://atcoder.jp/contests/abc378/tasks/abc378_f) | — | 木 DP |
| [G Everlasting LIDS](https://atcoder.jp/contests/abc378/tasks/abc378_g) | — | — |

### ABC379

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Cyclic](https://atcoder.jp/contests/abc379/tasks/abc379_a) | `巡回シフト` | — |
| [B Strawberries](https://atcoder.jp/contests/abc379/tasks/abc379_b) | `ランレングス圧縮`、`切り捨て除算` | — |
| [C Sowing Stones](https://atcoder.jp/contests/abc379/tasks/abc379_c) | `累積和` | — |
| [D Home Garden](https://atcoder.jp/contests/abc379/tasks/abc379_d) | `累積和` | キュー |
| [E Sum of All Substrings](https://atcoder.jp/contests/abc379/tasks/abc379_e) | `累積和` | 筆算の繰り上がり |
| [F Buildings 2](https://atcoder.jp/contests/abc379/tasks/abc379_f) | — | 単調スタック、Fenwick 木、クエリの先読み |
| [G Count Grid 3-coloring](https://atcoder.jp/contests/abc379/tasks/abc379_g) | — | 輪郭線 DP |

### ABC380

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 123233](https://atcoder.jp/contests/abc380/tasks/abc380_a) | `十進数の桁列`、`頻度表` | — |
| [B Hurdle Parsing](https://atcoder.jp/contests/abc380/tasks/abc380_b) | `隣接差分` | 区切り文字での分割 |
| [C Move Segment](https://atcoder.jp/contests/abc380/tasks/abc380_c) | `ランレングス圧縮` | — |
| [D Strange Mirroring](https://atcoder.jp/contests/abc380/tasks/abc380_d) | `二進数の桁列` | — |
| [E 1D Bucket Tool](https://atcoder.jp/contests/abc380/tasks/abc380_e) | — | 順序付き集合、Union-Find |
| [F Exchange Game](https://atcoder.jp/contests/abc380/tasks/abc380_f) | — | メモ化再帰 |
| [G Another Shuffle Window](https://atcoder.jp/contests/abc380/tasks/abc380_g) | `固定長スライド窓`、`転倒数`（列全体） | 窓内の転倒数の更新、mod での確率（逆元） |

### ABC381

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 11/22 String](https://atcoder.jp/contests/abc381/tasks/abc381_a) | — | — |
| [B 1122 String](https://atcoder.jp/contests/abc381/tasks/abc381_b) | `頻度表` | — |
| [C 11/22 Substring](https://atcoder.jp/contests/abc381/tasks/abc381_c) | `ランレングス圧縮` | — |
| [D 1122 Substring](https://atcoder.jp/contests/abc381/tasks/abc381_d) | `しゃくとり法` | — |
| [E 11/22 Subsequence](https://atcoder.jp/contests/abc381/tasks/abc381_e) | `答えで二分探索`、`累積和` | — |
| [F 1122 Subsequence](https://atcoder.jp/contests/abc381/tasks/abc381_f) | — | bitDP |
| [G Fibonacci Product](https://atcoder.jp/contests/abc381/tasks/abc381_g) | — | — |

### ABC382

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Daily Cookie](https://atcoder.jp/contests/abc382/tasks/abc382_a) | `出現回数` | — |
| [B Daily Cookie 2](https://atcoder.jp/contests/abc382/tasks/abc382_b) | `最終出現位置` | — |
| [C Kaiten Sushi](https://atcoder.jp/contests/abc382/tasks/abc382_c) | `累積最小値` | — |
| [D Keep Distance](https://atcoder.jp/contests/abc382/tasks/abc382_d) | — | DFS（経路の全列挙） |
| [E Expansion Packs](https://atcoder.jp/contests/abc382/tasks/abc382_e) | — | 期待値 DP、確率 DP |
| [F Falling Bars](https://atcoder.jp/contests/abc382/tasks/abc382_f) | — | 遅延セグメント木 |
| [G Tile Distance 3](https://atcoder.jp/contests/abc382/tasks/abc382_g) | — | — |

### ABC383

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Humidifier 1](https://atcoder.jp/contests/abc383/tasks/abc383_a) | — | — |
| [B Humidifier 2](https://atcoder.jp/contests/abc383/tasks/abc383_b) | `直積`、`添字の組合せ` | — |
| [C Humidifier 3](https://atcoder.jp/contests/abc383/tasks/abc383_c) | `四近傍` | 多始点 BFS |
| [D 9 Divisors](https://atcoder.jp/contests/abc383/tasks/abc383_d) | `しゃくとり法`、`素数列挙` | — |
| [E Sum of Max Matching](https://atcoder.jp/contests/abc383/tasks/abc383_e) | — | Union-Find |
| [F Diversity](https://atcoder.jp/contests/abc383/tasks/abc383_f) | — | ナップサック DP |
| [G Bar Cover](https://atcoder.jp/contests/abc383/tasks/abc383_g) | `固定長スライド窓` | 分割統治 |

### ABC384

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A aaaadaa](https://atcoder.jp/contests/abc384/tasks/abc384_a) | — | — |
| [B ARC Division](https://atcoder.jp/contests/abc384/tasks/abc384_b) | — | — |
| [C Perfect Standings](https://atcoder.jp/contests/abc384/tasks/abc384_c) | `全部分集合/ビット全探索`、`降順ソート` | — |
| [D Repeated Sequence](https://atcoder.jp/contests/abc384/tasks/abc384_d) | `繰り返し`（2 周）、`累積和`、`非負の剰余` | — |
| [E Takahashi is Slime 2](https://atcoder.jp/contests/abc384/tasks/abc384_e) | `四近傍` | 優先度付きキュー（貪欲） |
| [F Double Sum 2](https://atcoder.jp/contests/abc384/tasks/abc384_f) | — | — |
| [G Abs Sum](https://atcoder.jp/contests/abc384/tasks/abc384_g) | — | Mo's algorithm、Fenwick 木 |

### ABC385

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Equally](https://atcoder.jp/contests/abc385/tasks/abc385_a) | — | — |
| [B Santa Claus 1](https://atcoder.jp/contests/abc385/tasks/abc385_b) | `四近傍` | — |
| [C Illuminate Buildings](https://atcoder.jp/contests/abc385/tasks/abc385_c) | `間引き`、`ランレングス圧縮` | — |
| [D Santa Claus 2](https://atcoder.jp/contests/abc385/tasks/abc385_d) | — | 順序付き集合 |
| [E Snowflake Tree](https://atcoder.jp/contests/abc385/tasks/abc385_e) | `隣接リスト`、`降順ソート` | — |
| [F Visible Buildings](https://atcoder.jp/contests/abc385/tasks/abc385_f) | `隣接ペア` | — |
| [G Counting Buildings](https://atcoder.jp/contests/abc385/tasks/abc385_g) | — | 挿入 DP |

### ABC386

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Full House 2](https://atcoder.jp/contests/abc386/tasks/abc386_a) | `頻度表` | — |
| [B Calculator](https://atcoder.jp/contests/abc386/tasks/abc386_b) | `ランレングス圧縮`、`切り上げ除算` | — |
| [C Operate 1](https://atcoder.jp/contests/abc386/tasks/abc386_c) | — | 共通接頭辞の長さ |
| [D Diagonal Separation](https://atcoder.jp/contests/abc386/tasks/abc386_d) | `累積最小値` | — |
| [E Maximize XOR](https://atcoder.jp/contests/abc386/tasks/abc386_e) | `組合せ` | — |
| [F Operate K](https://atcoder.jp/contests/abc386/tasks/abc386_f) | `編集距離` | — |
| [G Many MST](https://atcoder.jp/contests/abc386/tasks/abc386_g) | — | — |

### ABC387

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Happy New Year 2025](https://atcoder.jp/contests/abc387/tasks/abc387_a) | — | — |
| [B 9x9 Sum](https://atcoder.jp/contests/abc387/tasks/abc387_b) | `直積` | — |
| [C Snake Numbers](https://atcoder.jp/contests/abc387/tasks/abc387_c) | — | 桁 DP |
| [D Snaky Walk](https://atcoder.jp/contests/abc387/tasks/abc387_d) | `四近傍` | グリッド BFS |
| [E Digit Sum Divisible 2](https://atcoder.jp/contests/abc387/tasks/abc387_e) | `桁和` | — |
| [F Count Arrays](https://atcoder.jp/contests/abc387/tasks/abc387_f) | — | functional graph の閉路検出、木 DP |
| [G Prime Circuit](https://atcoder.jp/contests/abc387/tasks/abc387_g) | — | 形式的冪級数 |

### ABC388

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A ?UPC](https://atcoder.jp/contests/abc388/tasks/abc388_a) | — | — |
| [B Heavy Snake](https://atcoder.jp/contests/abc388/tasks/abc388_b) | — | — |
| [C Various Kagamimochi](https://atcoder.jp/contests/abc388/tasks/abc388_c) | `しゃくとり法` | — |
| [D Coming of Age Celebration](https://atcoder.jp/contests/abc388/tasks/abc388_d) | `いもす法` | — |
| [E Simultaneous Kagamimochi](https://atcoder.jp/contests/abc388/tasks/abc388_e) | `答えで二分探索` | — |
| [F Dangerous Sugoroku](https://atcoder.jp/contests/abc388/tasks/abc388_f) | — | — |
| [G Simultaneous Kagamimochi 2](https://atcoder.jp/contests/abc388/tasks/abc388_g) | `答えで二分探索` | セグメント木 |

### ABC389

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 9x9](https://atcoder.jp/contests/abc389/tasks/abc389_a) | — | — |
| [B tcaF](https://atcoder.jp/contests/abc389/tasks/abc389_b) | — | — |
| [C Snake Queue](https://atcoder.jp/contests/abc389/tasks/abc389_c) | `累積和` | キュー |
| [D Squares in Circle](https://atcoder.jp/contests/abc389/tasks/abc389_d) | `しゃくとり法` | — |
| [E Square Price](https://atcoder.jp/contests/abc389/tasks/abc389_e) | `答えで二分探索` | — |
| [F Rated Range](https://atcoder.jp/contests/abc389/tasks/abc389_f) | — | Fenwick 木 |
| [G Odd Even Graph](https://atcoder.jp/contests/abc389/tasks/abc389_g) | `二項係数` ※ | — |

### ABC390

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 12435](https://atcoder.jp/contests/abc390/tasks/abc390_a) | — | — |
| [B Geometric Sequence](https://atcoder.jp/contests/abc390/tasks/abc390_b) | `固定長スライド窓` | — |
| [C Paint to make a rectangle](https://atcoder.jp/contests/abc390/tasks/abc390_c) | `最小最大値` | — |
| [D Stone XOR](https://atcoder.jp/contests/abc390/tasks/abc390_d) | — | 集合分割の全列挙 |
| [E Vitamin Balance](https://atcoder.jp/contests/abc390/tasks/abc390_e) | `答えで二分探索` | ナップサック DP |
| [F Double Sum 3](https://atcoder.jp/contests/abc390/tasks/abc390_f) | `出現位置表` | — |
| [G Permutation Concatenation](https://atcoder.jp/contests/abc390/tasks/abc390_g) | `二項係数` ※ | 形式的冪級数 |

### ABC391

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Lucky Direction](https://atcoder.jp/contests/abc391/tasks/abc391_a) | — | — |
| [B Seek Grid](https://atcoder.jp/contests/abc391/tasks/abc391_b) | `直積` | — |
| [C Pigeonhole Query](https://atcoder.jp/contests/abc391/tasks/abc391_c) | `頻度表` | — |
| [D Gravity](https://atcoder.jp/contests/abc391/tasks/abc391_d) | — | — |
| [E Hierarchical Majority Vote](https://atcoder.jp/contests/abc391/tasks/abc391_e) | `分割` | 木 DP |
| [F K-th Largest Triplet](https://atcoder.jp/contests/abc391/tasks/abc391_f) | `降順ソート` | 優先度付きキュー（上位 K 個の列挙） |
| [G Many LCS](https://atcoder.jp/contests/abc391/tasks/abc391_g) | `最長共通部分列の長さ` | bitDP |

### ABC392

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Shuffled Equation](https://atcoder.jp/contests/abc392/tasks/abc392_a) | `順列` | — |
| [B Who is Missing?](https://atcoder.jp/contests/abc392/tasks/abc392_b) | — | — |
| [C Bib](https://atcoder.jp/contests/abc392/tasks/abc392_c) | — | 逆置換 |
| [D Doubles](https://atcoder.jp/contests/abc392/tasks/abc392_d) | `添字の組合せ`、`頻度表` | — |
| [E Cables and Servers](https://atcoder.jp/contests/abc392/tasks/abc392_e) | — | Union-Find |
| [F Insert](https://atcoder.jp/contests/abc392/tasks/abc392_f) | — | Fenwick 木（k 番目の要素）、クエリの逆順処理 |
| [G Fine Triplets](https://atcoder.jp/contests/abc392/tasks/abc392_g) | — | 畳み込み |

### ABC393

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Poisonous Oyster](https://atcoder.jp/contests/abc393/tasks/abc393_a) | — | — |
| [B A..B..C](https://atcoder.jp/contests/abc393/tasks/abc393_b) | `添字の組合せ` | — |
| [C Make it Simple](https://atcoder.jp/contests/abc393/tasks/abc393_c) | `頻度表` | — |
| [D Swap to Gather](https://atcoder.jp/contests/abc393/tasks/abc393_d) | — | — |
| [E GCD of Subset](https://atcoder.jp/contests/abc393/tasks/abc393_e) | — | 調和級数の列挙 |
| [F Prefix LIS Query](https://atcoder.jp/contests/abc393/tasks/abc393_f) | `最長増加部分列長`、`下限境界` | クエリの先読み |
| [G Unevenness](https://atcoder.jp/contests/abc393/tasks/abc393_g) | — | 最小費用流 |

### ABC394

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 22222](https://atcoder.jp/contests/abc394/tasks/abc394_a) | `出現回数` | — |
| [B cat](https://atcoder.jp/contests/abc394/tasks/abc394_b) | — | — |
| [C Debug](https://atcoder.jp/contests/abc394/tasks/abc394_c) | — | — |
| [D Colorful Bracket Sequence](https://atcoder.jp/contests/abc394/tasks/abc394_d) | — | 括弧対応のスタック |
| [E Palindromic Shortest Path](https://atcoder.jp/contests/abc394/tasks/abc394_e) | — | 状態の BFS |
| [F Alkane](https://atcoder.jp/contests/abc394/tasks/abc394_f) | `降順ソート` | 木 DP |
| [G Dense Buildings](https://atcoder.jp/contests/abc394/tasks/abc394_g) | `クラスカル法` ※、`ダブリング` | — |

### ABC395

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Strictly Increasing?](https://atcoder.jp/contests/abc395/tasks/abc395_a) | `隣接ペア` | — |
| [B Make Target](https://atcoder.jp/contests/abc395/tasks/abc395_b) | — | — |
| [C Shortest Duplicate Subarray](https://atcoder.jp/contests/abc395/tasks/abc395_c) | `出現位置表`、`隣接差分` | — |
| [D Pigeon Swap](https://atcoder.jp/contests/abc395/tasks/abc395_d) | — | — |
| [E Flip Edge](https://atcoder.jp/contests/abc395/tasks/abc395_e) | `ダイクストラ法` ※ | 頂点倍化 |
| [F Smooth Occlusion](https://atcoder.jp/contests/abc395/tasks/abc395_f) | `答えで二分探索` | — |
| [G Minimum Steiner Tree 2](https://atcoder.jp/contests/abc395/tasks/abc395_g) | `ダイクストラ法` ※、`部分マスク列挙` | — |

### ABC396

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Triple Four](https://atcoder.jp/contests/abc396/tasks/abc396_a) | `固定長スライド窓` | — |
| [B Card Pile](https://atcoder.jp/contests/abc396/tasks/abc396_b) | — | スタック |
| [C Buy Balls](https://atcoder.jp/contests/abc396/tasks/abc396_c) | `降順ソート`、`累積和`、`累積最大値` | — |
| [D Minimum XOR Path](https://atcoder.jp/contests/abc396/tasks/abc396_d) | — | DFS（経路の全列挙） |
| [E Min of Restricted Sum](https://atcoder.jp/contests/abc396/tasks/abc396_e) | `二進数の桁列` | DFS（相対値の伝播） |
| [F Rotated Inversions](https://atcoder.jp/contests/abc396/tasks/abc396_f) | `転倒数`（初期値） | 値の巡回シフトによる転倒数の増減 |
| [G Flip Row or Col](https://atcoder.jp/contests/abc396/tasks/abc396_g) | `全部分集合/ビット全探索` | bitDP |

### ABC397

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Thermometer](https://atcoder.jp/contests/abc397/tasks/abc397_a) | — | — |
| [B Ticket Gate Log](https://atcoder.jp/contests/abc397/tasks/abc397_b) | — | — |
| [C Variety Split Easy](https://atcoder.jp/contests/abc397/tasks/abc397_c) | — | 接頭辞の種類数 |
| [D Cubes](https://atcoder.jp/contests/abc397/tasks/abc397_d) | — | — |
| [E Path Decomposition of a Tree](https://atcoder.jp/contests/abc397/tasks/abc397_e) | — | 木 DP、部分木のサイズ |
| [F Variety Split Hard](https://atcoder.jp/contests/abc397/tasks/abc397_f) | — | 接頭辞の種類数、遅延セグメント木 |
| [G Maximize Distance](https://atcoder.jp/contests/abc397/tasks/abc397_g) | `答えで二分探索` | 最小カット |

### ABC398

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Doors in the Center](https://atcoder.jp/contests/abc398/tasks/abc398_a) | — | — |
| [B Full House 3](https://atcoder.jp/contests/abc398/tasks/abc398_b) | `全部分集合/ビット全探索`、`頻度表` | — |
| [C Uniqueness](https://atcoder.jp/contests/abc398/tasks/abc398_c) | `頻度表` | — |
| [D Bonfire](https://atcoder.jp/contests/abc398/tasks/abc398_d) | — | — |
| [E Tree Game](https://atcoder.jp/contests/abc398/tasks/abc398_e) | `隣接リスト` | 二部グラフの彩色 |
| [F ABCBA](https://atcoder.jp/contests/abc398/tasks/abc398_f) | — | Manacher のアルゴリズム |
| [G Not Only Tree Game](https://atcoder.jp/contests/abc398/tasks/abc398_g) | — | 二部グラフの彩色 |

### ABC399

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Hamming Distance](https://atcoder.jp/contests/abc399/tasks/abc399_a) | `条件を満たす個数` | — |
| [B Ranking with Ties](https://atcoder.jp/contests/abc399/tasks/abc399_b) | `降順ソート` | — |
| [C Make it Forest](https://atcoder.jp/contests/abc399/tasks/abc399_c) | — | 連結成分の数（BFS・DFS） |
| [D Switch Seats](https://atcoder.jp/contests/abc399/tasks/abc399_d) | `出現位置表`、`隣接ペア` | — |
| [E Replace](https://atcoder.jp/contests/abc399/tasks/abc399_e) | — | functional graph の閉路検出 |
| [F Range Power Sum](https://atcoder.jp/contests/abc399/tasks/abc399_f) | `二項係数` ※ | — |
| [G Colorful Spanning Tree](https://atcoder.jp/contests/abc399/tasks/abc399_g) | — | マトロイド交差 |

### ABC400

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A ABC400 Party](https://atcoder.jp/contests/abc400/tasks/abc400_a) | — | — |
| [B Sum of Geometric Series](https://atcoder.jp/contests/abc400/tasks/abc400_b) | — | — |
| [C 2^a b^2](https://atcoder.jp/contests/abc400/tasks/abc400_c) | `整数平方根` | — |
| [D Takahashi the Wall Breaker](https://atcoder.jp/contests/abc400/tasks/abc400_d) | — | 01-BFS |
| [E Ringo's Favorite Numbers 3](https://atcoder.jp/contests/abc400/tasks/abc400_e) | `上限境界`、`素数列挙` | — |
| [F Happy Birthday! 3](https://atcoder.jp/contests/abc400/tasks/abc400_f) | `繰り返し`（2 周） | 区間 DP |
| [G Patisserie ABC 3](https://atcoder.jp/contests/abc400/tasks/abc400_g) | — | Alien DP |

### ABC401

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Status Code](https://atcoder.jp/contests/abc401/tasks/abc401_a) | — | — |
| [B Unauthorized](https://atcoder.jp/contests/abc401/tasks/abc401_b) | — | — |
| [C K-bonacci](https://atcoder.jp/contests/abc401/tasks/abc401_c) | `累積和` | — |
| [D Logical Filling](https://atcoder.jp/contests/abc401/tasks/abc401_d) | `ランレングス圧縮` | — |
| [E Reachable Set](https://atcoder.jp/contests/abc401/tasks/abc401_e) | — | Union-Find |
| [F Add One Edge 3](https://atcoder.jp/contests/abc401/tasks/abc401_f) | `しゃくとり法`、`累積和` | 木の直径 |
| [G Push Simultaneously](https://atcoder.jp/contests/abc401/tasks/abc401_g) | `答えで二分探索` | 二部マッチング |

### ABC402

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A CBC](https://atcoder.jp/contests/abc402/tasks/abc402_a) | — | — |
| [B Restaurant Queue](https://atcoder.jp/contests/abc402/tasks/abc402_b) | — | キュー |
| [C Dislike Foods](https://atcoder.jp/contests/abc402/tasks/abc402_c) | — | — |
| [D Line Crossing](https://atcoder.jp/contests/abc402/tasks/abc402_d) | `頻度表` | — |
| [E Payment Required](https://atcoder.jp/contests/abc402/tasks/abc402_e) | — | bitDP、期待値 DP |
| [F Path to Integer](https://atcoder.jp/contests/abc402/tasks/abc402_f) | — | 半分全列挙 |
| [G Sum of Prod of Mod of Linear](https://atcoder.jp/contests/abc402/tasks/abc402_g) | — | floor sum |

### ABC403

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Odd Position Sum](https://atcoder.jp/contests/abc403/tasks/abc403_a) | `間引き`、`総和` | — |
| [B Four Hidden](https://atcoder.jp/contests/abc403/tasks/abc403_b) | — | — |
| [C 403 Forbidden](https://atcoder.jp/contests/abc403/tasks/abc403_c) | — | — |
| [D Forbidden Difference](https://atcoder.jp/contests/abc403/tasks/abc403_d) | `頻度表`、`間引き` | 状態数の少ない DP |
| [E Forbidden Prefix](https://atcoder.jp/contests/abc403/tasks/abc403_e) | — | Trie |
| [F Shortest One Formula](https://atcoder.jp/contests/abc403/tasks/abc403_f) | — | — |
| [G Odd Position Sum Query](https://atcoder.jp/contests/abc403/tasks/abc403_g) | `座標圧縮` | セグメント木 |

### ABC404

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Not Found](https://atcoder.jp/contests/abc404/tasks/abc404_a) | `頻度表` | — |
| [B Grid Rotation](https://atcoder.jp/contests/abc404/tasks/abc404_b) | `右90度回転` | — |
| [C Cycle Graph?](https://atcoder.jp/contests/abc404/tasks/abc404_c) | `隣接リスト` | BFS・DFS（連結判定） |
| [D Goin' to the Zoo](https://atcoder.jp/contests/abc404/tasks/abc404_d) | `直積` | — |
| [E Bowls and Beans](https://atcoder.jp/contests/abc404/tasks/abc404_e) | — | — |
| [F Lost and Pound](https://atcoder.jp/contests/abc404/tasks/abc404_f) | — | 確率 DP |
| [G Specified Range Sums](https://atcoder.jp/contests/abc404/tasks/abc404_g) | `累積和` | ベルマン–フォード法 |

### ABC405

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Is it rated?](https://atcoder.jp/contests/abc405/tasks/abc405_a) | — | — |
| [B Not All](https://atcoder.jp/contests/abc405/tasks/abc405_b) | `頻度表` | — |
| [C Sum of Product](https://atcoder.jp/contests/abc405/tasks/abc405_c) | `累積和` | — |
| [D Escape Route](https://atcoder.jp/contests/abc405/tasks/abc405_d) | `四近傍` | 多始点 BFS |
| [E Fruit Lineup](https://atcoder.jp/contests/abc405/tasks/abc405_e) | `二項係数` ※ | — |
| [F Chord Crossing](https://atcoder.jp/contests/abc405/tasks/abc405_f) | — | Fenwick 木 |
| [G Range Shuffle Query](https://atcoder.jp/contests/abc405/tasks/abc405_g) | — | 平方分割 |

### ABC406

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Not Acceptable](https://atcoder.jp/contests/abc406/tasks/abc406_a) | — | — |
| [B Product Calculator](https://atcoder.jp/contests/abc406/tasks/abc406_b) | — | — |
| [C ~](https://atcoder.jp/contests/abc406/tasks/abc406_c) | `ランレングス圧縮`、`隣接ペア` | — |
| [D Garbage Removal](https://atcoder.jp/contests/abc406/tasks/abc406_d) | — | — |
| [E Popcount Sum 3](https://atcoder.jp/contests/abc406/tasks/abc406_e) | `二進数の桁列`、`二項係数` ※ | 桁 DP |
| [F Compare Tree Weights](https://atcoder.jp/contests/abc406/tasks/abc406_f) | — | オイラーツアー、Fenwick 木 |
| [G Travelling Salesman Problem](https://atcoder.jp/contests/abc406/tasks/abc406_g) | — | slope trick |

### ABC407

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Approximation](https://atcoder.jp/contests/abc407/tasks/abc407_a) | — | — |
| [B P(X or Y)](https://atcoder.jp/contests/abc407/tasks/abc407_b) | `直積`、`条件を満たす個数` | — |
| [C Security 2](https://atcoder.jp/contests/abc407/tasks/abc407_c) | `非負の剰余`、`隣接差分` | — |
| [D Domino Covering XOR](https://atcoder.jp/contests/abc407/tasks/abc407_d) | — | 候補の全列挙 |
| [E Most Valuable Parentheses](https://atcoder.jp/contests/abc407/tasks/abc407_e) | — | 優先度付きキュー（貪欲） |
| [F Sums of Sliding Window Maximum](https://atcoder.jp/contests/abc407/tasks/abc407_f) | `いもす法` | 単調スタック |
| [G Domino Covering SUM](https://atcoder.jp/contests/abc407/tasks/abc407_g) | — | 最小費用流 |

### ABC408

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Timeout](https://atcoder.jp/contests/abc408/tasks/abc408_a) | `隣接差分` | — |
| [B Compression](https://atcoder.jp/contests/abc408/tasks/abc408_b) | `重複除去` | — |
| [C Not All Covered](https://atcoder.jp/contests/abc408/tasks/abc408_c) | `いもす法` | — |
| [D Flip to Gather](https://atcoder.jp/contests/abc408/tasks/abc408_d) | `累積和`、`累積最大値` | — |
| [E Minimum OR Path](https://atcoder.jp/contests/abc408/tasks/abc408_e) | `二進数の桁列` | Union-Find |
| [F Athletic](https://atcoder.jp/contests/abc408/tasks/abc408_f) | — | セグメント木 |
| [G A/B < p/q < C/D](https://atcoder.jp/contests/abc408/tasks/abc408_g) | — | 連分数 |

### ABC409

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Conflict](https://atcoder.jp/contests/abc409/tasks/abc409_a) | — | — |
| [B Citation](https://atcoder.jp/contests/abc409/tasks/abc409_b) | `降順ソート` | — |
| [C Equilateral Triangle](https://atcoder.jp/contests/abc409/tasks/abc409_c) | `累積和`、`非負の剰余`、`頻度表` | — |
| [D String Rotation](https://atcoder.jp/contests/abc409/tasks/abc409_d) | — | — |
| [E Pair Annihilation](https://atcoder.jp/contests/abc409/tasks/abc409_e) | — | 木 DP |
| [F Connecting Points](https://atcoder.jp/contests/abc409/tasks/abc409_f) | — | 優先度付きキュー（貪欲）、Union-Find |
| [G Accumulation of Wealth](https://atcoder.jp/contests/abc409/tasks/abc409_g) | `二項係数` ※ | — |

### ABC410

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A G1](https://atcoder.jp/contests/abc410/tasks/abc410_a) | `条件を満たす個数` | — |
| [B Reverse Proxy](https://atcoder.jp/contests/abc410/tasks/abc410_b) | — | — |
| [C Rotatable Array](https://atcoder.jp/contests/abc410/tasks/abc410_c) | `非負の剰余` | 添字のオフセット管理 |
| [D XOR Shortest Walk](https://atcoder.jp/contests/abc410/tasks/abc410_d) | — | 頂点倍化 |
| [E Battles in a Row](https://atcoder.jp/contests/abc410/tasks/abc410_e) | — | 状態数の少ない DP |
| [F Balanced Rectangles](https://atcoder.jp/contests/abc410/tasks/abc410_f) | `転置`、`累積和`、`頻度表` | — |
| [G Longest Chord Chain](https://atcoder.jp/contests/abc410/tasks/abc410_g) | `繰り返し`（2 周） | — |

### ABC411

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Required Length](https://atcoder.jp/contests/abc411/tasks/abc411_a) | — | — |
| [B Distance Table](https://atcoder.jp/contests/abc411/tasks/abc411_b) | `累積和` | — |
| [C Black Intervals](https://atcoder.jp/contests/abc411/tasks/abc411_c) | `隣接ペア` | — |
| [D Conflict 2](https://atcoder.jp/contests/abc411/tasks/abc411_d) | — | クエリの逆順処理 |
| [E E [max]](https://atcoder.jp/contests/abc411/tasks/abc411_e) | `座標圧縮` | mod での確率（逆元） |
| [F Contraction](https://atcoder.jp/contests/abc411/tasks/abc411_f) | — | マージテク、Union-Find |
| [G Count Cycles](https://atcoder.jp/contests/abc411/tasks/abc411_g) | — | bitDP |

### ABC412

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Task Failed Successfully](https://atcoder.jp/contests/abc412/tasks/abc412_a) | `条件を満たす個数` | — |
| [B Precondition](https://atcoder.jp/contests/abc412/tasks/abc412_b) | `隣接ペア` | — |
| [C Giant Domino](https://atcoder.jp/contests/abc412/tasks/abc412_c) | `上限境界` | — |
| [D Make 2-Regular Graph](https://atcoder.jp/contests/abc412/tasks/abc412_d) | `順列`、`全部分集合/ビット全探索` | — |
| [E LCM Sequence](https://atcoder.jp/contests/abc412/tasks/abc412_e) | — | 区間篩 |
| [F Socks 4](https://atcoder.jp/contests/abc412/tasks/abc412_f) | `累積和` | 期待値 DP |
| [G Degree Harmony](https://atcoder.jp/contests/abc412/tasks/abc412_g) | — | 最小重み完全マッチング |

### ABC413

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Content Too Large](https://atcoder.jp/contests/abc413/tasks/abc413_a) | `総和` | — |
| [B cat 2](https://atcoder.jp/contests/abc413/tasks/abc413_b) | `直積`、`重複除去` | — |
| [C Large Queue](https://atcoder.jp/contests/abc413/tasks/abc413_c) | `ランレングス圧縮` | キュー |
| [D Make Geometric Sequence](https://atcoder.jp/contests/abc413/tasks/abc413_d) | `降順ソート` | — |
| [E Reverse 2^i](https://atcoder.jp/contests/abc413/tasks/abc413_e) | — | 分割統治 |
| [F No Passage](https://atcoder.jp/contests/abc413/tasks/abc413_f) | `四近傍` | 多始点 BFS |
| [G Big Banned Grid](https://atcoder.jp/contests/abc413/tasks/abc413_g) | `八近傍` | Union-Find |

### ABC414

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Streamer Takahashi](https://atcoder.jp/contests/abc414/tasks/abc414_a) | `条件を満たす個数` | — |
| [B String Too Long](https://atcoder.jp/contests/abc414/tasks/abc414_b) | `繰り返し`、`総和` | — |
| [C Palindromic in Both Bases](https://atcoder.jp/contests/abc414/tasks/abc414_c) | `回文判定` | 基数変換 |
| [D Transmission Mission](https://atcoder.jp/contests/abc414/tasks/abc414_d) | `隣接差分`、`上位` | — |
| [E Count A%B=C](https://atcoder.jp/contests/abc414/tasks/abc414_e) | — | 商の列挙 |
| [F Jump Traveling](https://atcoder.jp/contests/abc414/tasks/abc414_f) | — | BFS（最短距離） |
| [G AtCoder Express 4](https://atcoder.jp/contests/abc414/tasks/abc414_g) | — | 区間に辺を張る |

### ABC415

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Unsupported Type](https://atcoder.jp/contests/abc415/tasks/abc415_a) | — | — |
| [B Pick Two](https://atcoder.jp/contests/abc415/tasks/abc415_b) | `分割` | — |
| [C Mixture](https://atcoder.jp/contests/abc415/tasks/abc415_c) | — | bitDP |
| [D Get Many Stickers](https://atcoder.jp/contests/abc415/tasks/abc415_d) | `切り捨て除算` | — |
| [E Hungry Takahashi](https://atcoder.jp/contests/abc415/tasks/abc415_e) | — | グリッド DP |
| [F Max Combo](https://atcoder.jp/contests/abc415/tasks/abc415_f) | — | セグメント木 |
| [G Get Many Cola](https://atcoder.jp/contests/abc415/tasks/abc415_g) | — | ナップサック DP |

### ABC416

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Vacation Validation](https://atcoder.jp/contests/abc416/tasks/abc416_a) | — | — |
| [B 1D Akari](https://atcoder.jp/contests/abc416/tasks/abc416_b) | — | — |
| [C Concat (X-th)](https://atcoder.jp/contests/abc416/tasks/abc416_c) | `直積` | — |
| [D Match, Mod, Minimize 2](https://atcoder.jp/contests/abc416/tasks/abc416_d) | `降順ソート`、`しゃくとり法` | — |
| [E Development](https://atcoder.jp/contests/abc416/tasks/abc416_e) | `ワーシャルフロイド法`（初期計算） | 超頂点、辺追加時の距離更新 |
| [F Paint Tree 2](https://atcoder.jp/contests/abc416/tasks/abc416_f) | — | 木 DP |
| [G Concat (1st)](https://atcoder.jp/contests/abc416/tasks/abc416_g) | — | — |

### ABC417

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A A Substring](https://atcoder.jp/contests/abc417/tasks/abc417_a) | — | — |
| [B Search and Delete](https://atcoder.jp/contests/abc417/tasks/abc417_b) | — | — |
| [C Distance Indicators](https://atcoder.jp/contests/abc417/tasks/abc417_c) | `頻度表` | — |
| [D Takahashi's Expectation](https://atcoder.jp/contests/abc417/tasks/abc417_d) | `累積和`、`下限境界` | 状態数の少ない DP |
| [E A Path in A Dictionary](https://atcoder.jp/contests/abc417/tasks/abc417_e) | `隣接リスト` | BFS・DFS（到達判定） |
| [F Random Gathering](https://atcoder.jp/contests/abc417/tasks/abc417_f) | — | 遅延セグメント木、mod での確率（逆元） |
| [G Binary Cat](https://atcoder.jp/contests/abc417/tasks/abc417_g) | — | — |

### ABC418

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A I'm a teapot](https://atcoder.jp/contests/abc418/tasks/abc418_a) | — | — |
| [B You're a teapot](https://atcoder.jp/contests/abc418/tasks/abc418_b) | `全連続部分列` | — |
| [C Flush](https://atcoder.jp/contests/abc418/tasks/abc418_c) | `累積和`、`下限境界` | — |
| [D XNOR Operation](https://atcoder.jp/contests/abc418/tasks/abc418_d) | — | 状態数の少ない DP |
| [E Trapezium](https://atcoder.jp/contests/abc418/tasks/abc418_e) | `最大公約数`、`頻度表` | — |
| [F We're teapots](https://atcoder.jp/contests/abc418/tasks/abc418_f) | `二項係数` ※ | セグメント木 |
| [G Binary Operation](https://atcoder.jp/contests/abc418/tasks/abc418_g) | — | オートマトン |

### ABC419

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A AtCoder Language](https://atcoder.jp/contests/abc419/tasks/abc419_a) | — | — |
| [B Get Min](https://atcoder.jp/contests/abc419/tasks/abc419_b) | — | 優先度付きキュー |
| [C King's Summit](https://atcoder.jp/contests/abc419/tasks/abc419_c) | `最小最大値` | — |
| [D Substr Swap](https://atcoder.jp/contests/abc419/tasks/abc419_d) | `いもす法` | — |
| [E Subarray Sum Divisibility](https://atcoder.jp/contests/abc419/tasks/abc419_e) | `間引き` | 状態数の少ない DP |
| [F All Included](https://atcoder.jp/contests/abc419/tasks/abc419_f) | — | Aho–Corasick 法、bitDP |
| [G Count Simple Paths 2](https://atcoder.jp/contests/abc419/tasks/abc419_g) | — | — |

### ABC420

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A What month is it?](https://atcoder.jp/contests/abc420/tasks/abc420_a) | `非負の剰余` | — |
| [B Most Minority](https://atcoder.jp/contests/abc420/tasks/abc420_b) | — | — |
| [C Sum of Min Query](https://atcoder.jp/contests/abc420/tasks/abc420_c) | — | — |
| [D Toggle Maze](https://atcoder.jp/contests/abc420/tasks/abc420_d) | `四近傍` | グリッド BFS、頂点倍化 |
| [E Reachability Query](https://atcoder.jp/contests/abc420/tasks/abc420_e) | — | Union-Find |
| [F kirinuki](https://atcoder.jp/contests/abc420/tasks/abc420_f) | — | 単調スタック |
| [G sqrt(n²+n+X)](https://atcoder.jp/contests/abc420/tasks/abc420_g) | `約数列挙` | — |

### ABC421

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Misdelivery](https://atcoder.jp/contests/abc421/tasks/abc421_a) | — | — |
| [B Fibonacci Reversed](https://atcoder.jp/contests/abc421/tasks/abc421_b) | — | — |
| [C Alternated](https://atcoder.jp/contests/abc421/tasks/abc421_c) | `出現位置表` | — |
| [D RLE Moving](https://atcoder.jp/contests/abc421/tasks/abc421_d) | — | — |
| [E Yacht](https://atcoder.jp/contests/abc421/tasks/abc421_e) | — | メモ化再帰、期待値 DP |
| [F Erase between X and Y](https://atcoder.jp/contests/abc421/tasks/abc421_f) | — | 連結リスト |
| [G Increase to make it Increasing](https://atcoder.jp/contests/abc421/tasks/abc421_g) | `隣接差分` | 最小費用流 |

### ABC422

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Stage Clear](https://atcoder.jp/contests/abc422/tasks/abc422_a) | — | — |
| [B Looped Rope](https://atcoder.jp/contests/abc422/tasks/abc422_b) | `四近傍` | 番兵 |
| [C AtCoder AAC Contest](https://atcoder.jp/contests/abc422/tasks/abc422_c) | `切り捨て除算` | — |
| [D Least Unbalanced](https://atcoder.jp/contests/abc422/tasks/abc422_d) | — | — |
| [E Colinear](https://atcoder.jp/contests/abc422/tasks/abc422_e) | — | 乱択 |
| [F Eat and Ride](https://atcoder.jp/contests/abc422/tasks/abc422_f) | — | 頂点倍化 |
| [G Balls and Boxes](https://atcoder.jp/contests/abc422/tasks/abc422_g) | — | 形式的冪級数 |

### ABC423

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Scary Fee](https://atcoder.jp/contests/abc423/tasks/abc423_a) | `切り捨て除算` | — |
| [B Locked Rooms](https://atcoder.jp/contests/abc423/tasks/abc423_b) | `初出位置`、`最終出現位置` | — |
| [C Lock All Doors](https://atcoder.jp/contests/abc423/tasks/abc423_c) | `初出位置`、`最終出現位置` | — |
| [D Long Waiting](https://atcoder.jp/contests/abc423/tasks/abc423_d) | — | 優先度付きキュー |
| [E Sum of Subarrays](https://atcoder.jp/contests/abc423/tasks/abc423_e) | `累積和` | — |
| [F Loud Cicada](https://atcoder.jp/contests/abc423/tasks/abc423_f) | `最小公倍数`、`全部分集合/ビット全探索`、`包除原理` | — |
| [G Small Multiple 2](https://atcoder.jp/contests/abc423/tasks/abc423_g) | — | — |

### ABC424

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Isosceles](https://atcoder.jp/contests/abc424/tasks/abc424_a) | — | — |
| [B Perfect](https://atcoder.jp/contests/abc424/tasks/abc424_b) | — | — |
| [C New Skill Acquired](https://atcoder.jp/contests/abc424/tasks/abc424_c) | — | BFS・DFS（到達判定） |
| [D 2x2 Erasing 2](https://atcoder.jp/contests/abc424/tasks/abc424_d) | — | bitDP |
| [E Cut in Half](https://atcoder.jp/contests/abc424/tasks/abc424_e) | `答えで二分探索`、`頻度表` | — |
| [F Adding Chords](https://atcoder.jp/contests/abc424/tasks/abc424_f) | — | 遅延セグメント木 |
| [G Set list](https://atcoder.jp/contests/abc424/tasks/abc424_g) | `降順ソート` | — |

### ABC425

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Sigma Cubes](https://atcoder.jp/contests/abc425/tasks/abc425_a) | `総和` | — |
| [B Find Permutation 2](https://atcoder.jp/contests/abc425/tasks/abc425_b) | `順列` | — |
| [C Rotate and Sum Query](https://atcoder.jp/contests/abc425/tasks/abc425_c) | `繰り返し`（2 周）、`累積和`、`非負の剰余` | — |
| [D Ulam-Warburton Automaton](https://atcoder.jp/contests/abc425/tasks/abc425_d) | `四近傍` | BFS（キューで更新を伝播） |
| [E Count Sequences 2](https://atcoder.jp/contests/abc425/tasks/abc425_e) | — | パスカルの三角形 |
| [F Inserting Process](https://atcoder.jp/contests/abc425/tasks/abc425_f) | — | bitDP |
| [G Sum of Min of XOR](https://atcoder.jp/contests/abc425/tasks/abc425_g) | — | Trie |

### ABC426

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A OS Versions](https://atcoder.jp/contests/abc426/tasks/abc426_a) | — | — |
| [B The Odd One Out](https://atcoder.jp/contests/abc426/tasks/abc426_b) | `頻度表` | — |
| [C Upgrade Required](https://atcoder.jp/contests/abc426/tasks/abc426_c) | — | — |
| [D Pop and Insert](https://atcoder.jp/contests/abc426/tasks/abc426_d) | `ランレングス圧縮`、`出現回数` | — |
| [E Closest Moment](https://atcoder.jp/contests/abc426/tasks/abc426_e) | — | 点と線分の距離 |
| [F Clearance](https://atcoder.jp/contests/abc426/tasks/abc426_f) | — | 遅延セグメント木 |
| [G Range Knapsack Query](https://atcoder.jp/contests/abc426/tasks/abc426_g) | — | 分割統治、ナップサック DP |

### ABC427

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A ABC -> AC](https://atcoder.jp/contests/abc427/tasks/abc427_a) | — | — |
| [B Sum of Digits Sequence](https://atcoder.jp/contests/abc427/tasks/abc427_b) | `桁和` | — |
| [C Bipartize](https://atcoder.jp/contests/abc427/tasks/abc427_c) | `全部分集合/ビット全探索` | — |
| [D The Simple Game](https://atcoder.jp/contests/abc427/tasks/abc427_d) | — | 後退解析 |
| [E Wind Cleaning](https://atcoder.jp/contests/abc427/tasks/abc427_e) | — | 状態の BFS |
| [F Not Adjacent](https://atcoder.jp/contests/abc427/tasks/abc427_f) | — | 半分全列挙 |
| [G Takahashi's Expectation 2](https://atcoder.jp/contests/abc427/tasks/abc427_g) | — | — |

### ABC428

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Grandma's Footsteps](https://atcoder.jp/contests/abc428/tasks/abc428_a) | — | — |
| [B Most Frequent Substrings](https://atcoder.jp/contests/abc428/tasks/abc428_b) | `固定長スライド窓`、`頻度表` | — |
| [C Brackets Stack Query](https://atcoder.jp/contests/abc428/tasks/abc428_c) | `累積和`、`累積最小値` | スタック |
| [D 183184](https://atcoder.jp/contests/abc428/tasks/abc428_d) | `整数平方根` | — |
| [E Farthest Vertex](https://atcoder.jp/contests/abc428/tasks/abc428_e) | — | 木の直径 |
| [F Pyramid Alignment](https://atcoder.jp/contests/abc428/tasks/abc428_f) | — | スタック |
| [G Necklace](https://atcoder.jp/contests/abc428/tasks/abc428_g) | — | — |

### ABC429

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Too Many Requests](https://atcoder.jp/contests/abc429/tasks/abc429_a) | — | — |
| [B N - 1](https://atcoder.jp/contests/abc429/tasks/abc429_b) | `総和` | — |
| [C Odd One Subsequence](https://atcoder.jp/contests/abc429/tasks/abc429_c) | `頻度表` | — |
| [D On AtCoder Conference](https://atcoder.jp/contests/abc429/tasks/abc429_d) | `繰り返し`（2 周）、`座標圧縮`、`頻度表`、`しゃくとり法` | — |
| [E Hit and Away](https://atcoder.jp/contests/abc429/tasks/abc429_e) | — | 多始点 BFS |
| [F Shortest Path Query](https://atcoder.jp/contests/abc429/tasks/abc429_f) | — | セグメント木 |
| [G Sum of Pow of Mod of Linear](https://atcoder.jp/contests/abc429/tasks/abc429_g) | `最大公約数` | — |

### ABC430

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Candy Cookie Law](https://atcoder.jp/contests/abc430/tasks/abc430_a) | — | — |
| [B Count Subgrid](https://atcoder.jp/contests/abc430/tasks/abc430_b) | `直積`、`重複除去` | — |
| [C Truck Driver](https://atcoder.jp/contests/abc430/tasks/abc430_c) | `累積和`、`下限境界` | — |
| [D Neighbor Distance](https://atcoder.jp/contests/abc430/tasks/abc430_d) | — | 順序付き集合 |
| [E Shift String](https://atcoder.jp/contests/abc430/tasks/abc430_e) | `繰り返し`（2 周） | Z-algorithm |
| [F Back and Forth Filling](https://atcoder.jp/contests/abc430/tasks/abc430_f) | `いもす法` | — |
| [G Range Set Modifying Query](https://atcoder.jp/contests/abc430/tasks/abc430_g) | — | Segment Tree Beats |

### ABC431

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Robot Balance](https://atcoder.jp/contests/abc431/tasks/abc431_a) | — | — |
| [B Robot Weight](https://atcoder.jp/contests/abc431/tasks/abc431_b) | — | — |
| [C Robot Factory](https://atcoder.jp/contests/abc431/tasks/abc431_c) | `上位`、`下位` | — |
| [D Robot Customize](https://atcoder.jp/contests/abc431/tasks/abc431_d) | — | ナップサック DP |
| [E Reflection on Grid](https://atcoder.jp/contests/abc431/tasks/abc431_e) | — | 01-BFS |
| [F Almost Sorted 2](https://atcoder.jp/contests/abc431/tasks/abc431_f) | `二項係数` ※、`頻度表`、`累積和` | — |
| [G One Time Swap 2](https://atcoder.jp/contests/abc431/tasks/abc431_g) | — | Fenwick 木 |

### ABC432

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Permute to Maximize](https://atcoder.jp/contests/abc432/tasks/abc432_a) | `降順ソート` | — |
| [B Permute to Minimize](https://atcoder.jp/contests/abc432/tasks/abc432_b) | — | — |
| [C Candy Tribulation](https://atcoder.jp/contests/abc432/tasks/abc432_c) | — | — |
| [D Suddenly, A Tempest](https://atcoder.jp/contests/abc432/tasks/abc432_d) | — | Union-Find |
| [E Clamp](https://atcoder.jp/contests/abc432/tasks/abc432_e) | `累積和`、`頻度表` | Fenwick 木 |
| [F Candy Redistribution](https://atcoder.jp/contests/abc432/tasks/abc432_f) | `全部分集合/ビット全探索`、`総和` | bitDP |
| [G Sum of Binom(A, B)](https://atcoder.jp/contests/abc432/tasks/abc432_g) | `頻度表` | 畳み込み |

### ABC433

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Happy Birthday! 4](https://atcoder.jp/contests/abc433/tasks/abc433_a) | — | — |
| [B Nearest Taller](https://atcoder.jp/contests/abc433/tasks/abc433_b) | — | — |
| [C 1122 Substring 2](https://atcoder.jp/contests/abc433/tasks/abc433_c) | `ランレングス圧縮` | — |
| [D 183183](https://atcoder.jp/contests/abc433/tasks/abc433_d) | `十進数の桁列`、`頻度表` | — |
| [E Max Matrix 2](https://atcoder.jp/contests/abc433/tasks/abc433_e) | — | — |
| [F 1122 Subsequence 2](https://atcoder.jp/contests/abc433/tasks/abc433_f) | `累積和`、`二項係数` ※ | — |
| [G Substring Game](https://atcoder.jp/contests/abc433/tasks/abc433_g) | — | Suffix Automaton、後退解析 |

### ABC434

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Balloon Trip](https://atcoder.jp/contests/abc434/tasks/abc434_a) | `切り捨て除算` | — |
| [B Bird Watching](https://atcoder.jp/contests/abc434/tasks/abc434_b) | `頻度表` | — |
| [C Flapping Takahashi](https://atcoder.jp/contests/abc434/tasks/abc434_c) | — | — |
| [D Clouds](https://atcoder.jp/contests/abc434/tasks/abc434_d) | `二次元いもす法`、`二次元累積和` | — |
| [E Distribute Bunnies](https://atcoder.jp/contests/abc434/tasks/abc434_e) | `座標圧縮` | Union-Find |
| [F Concat (2nd)](https://atcoder.jp/contests/abc434/tasks/abc434_f) | — | 連結順のソート |
| [G Keyboard](https://atcoder.jp/contests/abc434/tasks/abc434_g) | — | セグメント木 |

### ABC435

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Triangular Number](https://atcoder.jp/contests/abc435/tasks/abc435_a) | `総和` | — |
| [B No-Divisible Range](https://atcoder.jp/contests/abc435/tasks/abc435_b) | `添字の組合せ`、`総和` | — |
| [C Domino](https://atcoder.jp/contests/abc435/tasks/abc435_c) | `累積最大値` | — |
| [D Reachability Query 2](https://atcoder.jp/contests/abc435/tasks/abc435_d) | — | BFS・DFS（到達判定） |
| [E Cover query](https://atcoder.jp/contests/abc435/tasks/abc435_e) | — | 順序付き集合 |
| [F Cat exercise](https://atcoder.jp/contests/abc435/tasks/abc435_f) | — | 単調スタック、木 DP |
| [G Domino Arrangement](https://atcoder.jp/contests/abc435/tasks/abc435_g) | — | — |

### ABC436

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A o-padding](https://atcoder.jp/contests/abc436/tasks/abc436_a) | — | — |
| [B Magic Square](https://atcoder.jp/contests/abc436/tasks/abc436_b) | — | — |
| [C 2x2 Placing](https://atcoder.jp/contests/abc436/tasks/abc436_c) | `八近傍` | — |
| [D Teleport Maze](https://atcoder.jp/contests/abc436/tasks/abc436_d) | `四近傍` | グリッド BFS |
| [E Minimum Swap](https://atcoder.jp/contests/abc436/tasks/abc436_e) | — | 置換のサイクル分解 |
| [F Starry Landscape Photo](https://atcoder.jp/contests/abc436/tasks/abc436_f) | — | Fenwick 木（転倒数） |
| [G Linear Inequation](https://atcoder.jp/contests/abc436/tasks/abc436_g) | — | — |

### ABC437

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Feet](https://atcoder.jp/contests/abc437/tasks/abc437_a) | — | — |
| [B Tombola](https://atcoder.jp/contests/abc437/tasks/abc437_b) | — | — |
| [C Reindeer and Sleigh 2](https://atcoder.jp/contests/abc437/tasks/abc437_c) | — | — |
| [D Sum of Differences](https://atcoder.jp/contests/abc437/tasks/abc437_d) | `累積和`、`下限境界` | — |
| [E Sort Arrays](https://atcoder.jp/contests/abc437/tasks/abc437_e) | — | Trie |
| [F Manhattan Christmas Tree 2](https://atcoder.jp/contests/abc437/tasks/abc437_f) | — | セグメント木、45 度回転 |
| [G Colorful Christmas Tree](https://atcoder.jp/contests/abc437/tasks/abc437_g) | — | 最大流、二部グラフの彩色 |

### ABC438

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A First Contest of the Year](https://atcoder.jp/contests/abc438/tasks/abc438_a) | — | — |
| [B Substring 2](https://atcoder.jp/contests/abc438/tasks/abc438_b) | `固定長スライド窓`、`非負の剰余` | — |
| [C 1D puyopuyo](https://atcoder.jp/contests/abc438/tasks/abc438_c) | — | スタック |
| [D Tail of Snake](https://atcoder.jp/contests/abc438/tasks/abc438_d) | — | 状態数の少ない DP |
| [E Heavy Buckets](https://atcoder.jp/contests/abc438/tasks/abc438_e) | `ダブリング` | — |
| [F Sum of Mex](https://atcoder.jp/contests/abc438/tasks/abc438_f) | — | — |
| [G Sum of Min](https://atcoder.jp/contests/abc438/tasks/abc438_g) | `最大公約数` | — |

### ABC439

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 2^n - 2*n](https://atcoder.jp/contests/abc439/tasks/abc439_a) | `繰り返し二乗法` | — |
| [B Happy Number](https://atcoder.jp/contests/abc439/tasks/abc439_b) | `十進数の桁列` | — |
| [C 2026](https://atcoder.jp/contests/abc439/tasks/abc439_c) | `頻度表` | — |
| [D Kadomatsu Subsequence](https://atcoder.jp/contests/abc439/tasks/abc439_d) | `頻度表` | — |
| [E Kite](https://atcoder.jp/contests/abc439/tasks/abc439_e) | `最長増加部分列長` | — |
| [F Beautiful Kadomatsu](https://atcoder.jp/contests/abc439/tasks/abc439_f) | — | Fenwick 木 |
| [G Sugoroku 6](https://atcoder.jp/contests/abc439/tasks/abc439_g) | — | 形式的冪級数 |

### ABC440

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Octave](https://atcoder.jp/contests/abc440/tasks/abc440_a) | — | — |
| [B Trifecta](https://atcoder.jp/contests/abc440/tasks/abc440_b) | `添字付き列挙`、`下位` | — |
| [C Striped Horse](https://atcoder.jp/contests/abc440/tasks/abc440_c) | `繰り返し`（2 周）、`非負の剰余`、`固定長スライド窓` | — |
| [D Forbidden List 2](https://atcoder.jp/contests/abc440/tasks/abc440_d) | `下限境界` | — |
| [E Cookies](https://atcoder.jp/contests/abc440/tasks/abc440_e) | `降順ソート` | 優先度付きキュー（上位 K 個の列挙） |
| [F Egoism](https://atcoder.jp/contests/abc440/tasks/abc440_f) | — | — |
| [G Haunted House](https://atcoder.jp/contests/abc440/tasks/abc440_g) | — | — |

### ABC441

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Black Square](https://atcoder.jp/contests/abc441/tasks/abc441_a) | — | — |
| [B Two Languages](https://atcoder.jp/contests/abc441/tasks/abc441_b) | — | — |
| [C Sake or Water](https://atcoder.jp/contests/abc441/tasks/abc441_c) | `降順ソート`、`上位`、`累積和` | — |
| [D Paid Walk](https://atcoder.jp/contests/abc441/tasks/abc441_d) | — | DFS（経路の全列挙） |
| [E A > B substring](https://atcoder.jp/contests/abc441/tasks/abc441_e) | `累積和`、`転倒数`（累積和の列を逆順にする） | — |
| [F Must Buy](https://atcoder.jp/contests/abc441/tasks/abc441_f) | — | ナップサック DP |
| [G Takoyaki and Flip](https://atcoder.jp/contests/abc441/tasks/abc441_g) | — | 遅延セグメント木 |

### ABC442

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Count .](https://atcoder.jp/contests/abc442/tasks/abc442_a) | `出現回数` | — |
| [B Music Player](https://atcoder.jp/contests/abc442/tasks/abc442_b) | — | — |
| [C Peer Review](https://atcoder.jp/contests/abc442/tasks/abc442_c) | — | — |
| [D Swap and Range Sum](https://atcoder.jp/contests/abc442/tasks/abc442_d) | `累積和` | — |
| [E Laser Takahashi](https://atcoder.jp/contests/abc442/tasks/abc442_e) | — | 偏角ソート |
| [F Diagonal Separation 2](https://atcoder.jp/contests/abc442/tasks/abc442_f) | `累積最小値` | 状態数の少ない DP |
| [G Lightweight Knapsack](https://atcoder.jp/contests/abc442/tasks/abc442_g) | `分割`、`降順ソート` | — |

### ABC443

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Append s](https://atcoder.jp/contests/abc443/tasks/abc443_a) | — | — |
| [B Setsubun](https://atcoder.jp/contests/abc443/tasks/abc443_b) | — | — |
| [C Chokutter Addiction](https://atcoder.jp/contests/abc443/tasks/abc443_c) | — | — |
| [D Pawn Line](https://atcoder.jp/contests/abc443/tasks/abc443_d) | — | 左右 2 回の走査 |
| [E Climbing Silver](https://atcoder.jp/contests/abc443/tasks/abc443_e) | — | グリッド DP |
| [F Non-Increasing Number](https://atcoder.jp/contests/abc443/tasks/abc443_f) | — | 状態の BFS |
| [G Another Mod of Linear Problem](https://atcoder.jp/contests/abc443/tasks/abc443_g) | — | floor sum |

### ABC444

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Repdigit](https://atcoder.jp/contests/abc444/tasks/abc444_a) | — | — |
| [B Digit Sum](https://atcoder.jp/contests/abc444/tasks/abc444_b) | `桁和` | — |
| [C AtCoder Riko](https://atcoder.jp/contests/abc444/tasks/abc444_c) | — | — |
| [D Many Repunit Sum](https://atcoder.jp/contests/abc444/tasks/abc444_d) | `いもす法` | 筆算の繰り上がり |
| [E Sparse Range](https://atcoder.jp/contests/abc444/tasks/abc444_e) | `しゃくとり法` | 順序付き多重集合 |
| [F Half and Median](https://atcoder.jp/contests/abc444/tasks/abc444_f) | `答えで二分探索` | — |
| [G Kyoen](https://atcoder.jp/contests/abc444/tasks/abc444_g) | — | ガウス整数 |

### ABC445

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Strong Word](https://atcoder.jp/contests/abc445/tasks/abc445_a) | — | — |
| [B Center Alignment](https://atcoder.jp/contests/abc445/tasks/abc445_b) | — | — |
| [C Sugoroku Destination](https://atcoder.jp/contests/abc445/tasks/abc445_c) | — | — |
| [D Reconstruct Chocolate](https://atcoder.jp/contests/abc445/tasks/abc445_d) | — | — |
| [E Many LCMs](https://atcoder.jp/contests/abc445/tasks/abc445_e) | `素因数分解`、`素数列挙` | — |
| [F Exactly K Steps 2](https://atcoder.jp/contests/abc445/tasks/abc445_f) | `繰り返し二乗法` | 行列累乗 |
| [G Knight Placement](https://atcoder.jp/contests/abc445/tasks/abc445_g) | `最大公約数` | 最大流、二部グラフの彩色 |

### ABC446

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Handmaid](https://atcoder.jp/contests/abc446/tasks/abc446_a) | — | — |
| [B Greedy Draft](https://atcoder.jp/contests/abc446/tasks/abc446_b) | — | — |
| [C Omelette Restaurant](https://atcoder.jp/contests/abc446/tasks/abc446_c) | — | キュー |
| [D Max Straight](https://atcoder.jp/contests/abc446/tasks/abc446_d) | — | 状態数の少ない DP |
| [E Multiple-Free Sequences](https://atcoder.jp/contests/abc446/tasks/abc446_e) | — | functional graph の閉路検出 |
| [F Reachable Set 2](https://atcoder.jp/contests/abc446/tasks/abc446_f) | — | BFS・DFS（到達判定） |
| [G 221 Subsequence](https://atcoder.jp/contests/abc446/tasks/abc446_g) | — | — |

### ABC447

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Seats 2](https://atcoder.jp/contests/abc447/tasks/abc447_a) | `切り上げ除算` | — |
| [B mpp](https://atcoder.jp/contests/abc447/tasks/abc447_b) | `頻度表` | — |
| [C Insert and Erase A](https://atcoder.jp/contests/abc447/tasks/abc447_c) | `ランレングス圧縮` | — |
| [D Take ABC 2](https://atcoder.jp/contests/abc447/tasks/abc447_d) | — | — |
| [E Divide Graph](https://atcoder.jp/contests/abc447/tasks/abc447_e) | — | Union-Find |
| [F Centipede Graph](https://atcoder.jp/contests/abc447/tasks/abc447_f) | — | 木 DP |
| [G Div. 1 & Div. 2](https://atcoder.jp/contests/abc447/tasks/abc447_g) | `累積最大値` | — |

### ABC448

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A chmin](https://atcoder.jp/contests/abc448/tasks/abc448_a) | `累積最小値` | — |
| [B Pepper Addiction](https://atcoder.jp/contests/abc448/tasks/abc448_b) | — | — |
| [C Except and Min](https://atcoder.jp/contests/abc448/tasks/abc448_c) | `添字付き列挙`、`下位` | — |
| [D Integer-duplicated Path](https://atcoder.jp/contests/abc448/tasks/abc448_d) | — | DFS 順 |
| [E Simple Division](https://atcoder.jp/contests/abc448/tasks/abc448_e) | `ダブリング` | — |
| [F Authentic Traveling Salesman Problem](https://atcoder.jp/contests/abc448/tasks/abc448_f) | — | Mo's algorithm |
| [G Conquest](https://atcoder.jp/contests/abc448/tasks/abc448_g) | — | — |

### ABC449

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A π](https://atcoder.jp/contests/abc449/tasks/abc449_a) | — | — |
| [B Deconstruct Chocolate](https://atcoder.jp/contests/abc449/tasks/abc449_b) | — | — |
| [C Comfortable Distance](https://atcoder.jp/contests/abc449/tasks/abc449_c) | `累積和`、`頻度表` | — |
| [D Make Target 2](https://atcoder.jp/contests/abc449/tasks/abc449_d) | — | — |
| [E A += v](https://atcoder.jp/contests/abc449/tasks/abc449_e) | — | Fenwick 木（k 番目の要素）、クエリの先読み |
| [F Grid Clipping](https://atcoder.jp/contests/abc449/tasks/abc449_f) | — | 順序付き多重集合 |
| [G Many Repunit Sum 2](https://atcoder.jp/contests/abc449/tasks/abc449_g) | — | — |

### ABC450

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 3,2,1,GO](https://atcoder.jp/contests/abc450/tasks/abc450_a) | — | — |
| [B Split Ticketing](https://atcoder.jp/contests/abc450/tasks/abc450_b) | `添字の組合せ` | — |
| [C Puddles](https://atcoder.jp/contests/abc450/tasks/abc450_c) | `四近傍` | グリッド BFS |
| [D Minimize Range](https://atcoder.jp/contests/abc450/tasks/abc450_d) | `非負の剰余` | — |
| [E Fibonacci String](https://atcoder.jp/contests/abc450/tasks/abc450_e) | — | メモ化再帰 |
| [F Strongly Connected 2](https://atcoder.jp/contests/abc450/tasks/abc450_f) | — | 遅延セグメント木 |
| [G Random Subtraction](https://atcoder.jp/contests/abc450/tasks/abc450_g) | — | mod での確率（逆元） |

### ABC451

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A illegal](https://atcoder.jp/contests/abc451/tasks/abc451_a) | — | — |
| [B Personnel Change](https://atcoder.jp/contests/abc451/tasks/abc451_b) | `頻度表` | — |
| [C Understory](https://atcoder.jp/contests/abc451/tasks/abc451_c) | — | 優先度付きキュー |
| [D Concat Power of 2](https://atcoder.jp/contests/abc451/tasks/abc451_d) | — | — |
| [E Tree Distance](https://atcoder.jp/contests/abc451/tasks/abc451_e) | `クラスカル法` ※ | — |
| [F Make Bipartite 3](https://atcoder.jp/contests/abc451/tasks/abc451_f) | — | マージテク、二部グラフの彩色 |
| [G Minimum XOR Walk](https://atcoder.jp/contests/abc451/tasks/abc451_g) | — | XOR 基底 |

### ABC452

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Gothec](https://atcoder.jp/contests/abc452/tasks/abc452_a) | — | — |
| [B Draw Frame](https://atcoder.jp/contests/abc452/tasks/abc452_b) | — | — |
| [C Fishbones](https://atcoder.jp/contests/abc452/tasks/abc452_c) | — | — |
| [D No-Subsequence Substring](https://atcoder.jp/contests/abc452/tasks/abc452_d) | — | 状態数の少ない DP |
| [E You WILL Like Sigma Problem](https://atcoder.jp/contests/abc452/tasks/abc452_e) | `累積和` | 調和級数の列挙 |
| [F Interval Inversion Count](https://atcoder.jp/contests/abc452/tasks/abc452_f) | `しゃくとり法` | Fenwick 木（転倒数） |
| [G 221 Substring](https://atcoder.jp/contests/abc452/tasks/abc452_g) | `ランレングス圧縮` | — |

### ABC453

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Trimo](https://atcoder.jp/contests/abc453/tasks/abc453_a) | — | — |
| [B Sensor Data Logging](https://atcoder.jp/contests/abc453/tasks/abc453_b) | — | — |
| [C Sneaking Glances](https://atcoder.jp/contests/abc453/tasks/abc453_c) | `全部分集合/ビット全探索` | — |
| [D Go Straight](https://atcoder.jp/contests/abc453/tasks/abc453_d) | `四近傍` | 状態の BFS |
| [E Team Division](https://atcoder.jp/contests/abc453/tasks/abc453_e) | `いもす法`、`二項係数` ※、`累積和` | — |
| [F Avoid Division](https://atcoder.jp/contests/abc453/tasks/abc453_f) | — | 木の重心 |
| [G Copy Query](https://atcoder.jp/contests/abc453/tasks/abc453_g) | — | 永続セグメント木 |

### ABC454

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Closed interval](https://atcoder.jp/contests/abc454/tasks/abc454_a) | — | — |
| [B Mapping](https://atcoder.jp/contests/abc454/tasks/abc454_b) | `重複除去` | — |
| [C Straw Millionaire](https://atcoder.jp/contests/abc454/tasks/abc454_c) | `隣接リスト` | BFS・DFS（到達判定） |
| [D (xx)](https://atcoder.jp/contests/abc454/tasks/abc454_d) | — | スタック |
| [E LRUD Moving](https://atcoder.jp/contests/abc454/tasks/abc454_e) | — | — |
| [F Make it Palindrome 2](https://atcoder.jp/contests/abc454/tasks/abc454_f) | `隣接差分`、`非負の剰余` | — |
| [G Mode in the Subtree](https://atcoder.jp/contests/abc454/tasks/abc454_g) | — | DSU on Tree |

### ABC455

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 455](https://atcoder.jp/contests/abc455/tasks/abc455_a) | — | — |
| [B Spiral Galaxy](https://atcoder.jp/contests/abc455/tasks/abc455_b) | — | — |
| [C Vanish](https://atcoder.jp/contests/abc455/tasks/abc455_c) | `頻度表`、`上位`、`降順ソート` | — |
| [D Card Pile Query](https://atcoder.jp/contests/abc455/tasks/abc455_d) | — | 連結リスト |
| [E Unbalanced ABC Substrings](https://atcoder.jp/contests/abc455/tasks/abc455_e) | `累積和`、`頻度表`、`包除原理` | — |
| [F Merge Slimes 2](https://atcoder.jp/contests/abc455/tasks/abc455_f) | — | 遅延セグメント木 |
| [G Balanced Subarrays](https://atcoder.jp/contests/abc455/tasks/abc455_g) | `しゃくとり法`、`累積和` | 乱数ハッシュ |

### ABC456

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Dice](https://atcoder.jp/contests/abc456/tasks/abc456_a) | — | — |
| [B 456](https://atcoder.jp/contests/abc456/tasks/abc456_b) | `直積` | — |
| [C Not Adjacent](https://atcoder.jp/contests/abc456/tasks/abc456_c) | `隣接ペア` | — |
| [D Not Adjacent 2](https://atcoder.jp/contests/abc456/tasks/abc456_d) | — | 状態数の少ない DP |
| [E Endless Holidays](https://atcoder.jp/contests/abc456/tasks/abc456_e) | — | 頂点倍化、トポロジカルソート |
| [F Plan Holidays](https://atcoder.jp/contests/abc456/tasks/abc456_f) | — | セグメント木 |
| [G Count Holidays](https://atcoder.jp/contests/abc456/tasks/abc456_g) | `総積`、`包除原理` | — |

### ABC457

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Array](https://atcoder.jp/contests/abc457/tasks/abc457_a) | — | — |
| [B Arrays](https://atcoder.jp/contests/abc457/tasks/abc457_b) | — | — |
| [C Long Sequence](https://atcoder.jp/contests/abc457/tasks/abc457_c) | — | — |
| [D Raise Minimum](https://atcoder.jp/contests/abc457/tasks/abc457_d) | `答えで二分探索` | — |
| [E Crossing Table Cloth](https://atcoder.jp/contests/abc457/tasks/abc457_e) | `累積最小値`、`下限境界` | — |
| [F Second Gap](https://atcoder.jp/contests/abc457/tasks/abc457_f) | — | 挿入 DP |
| [G Catch All Apples](https://atcoder.jp/contests/abc457/tasks/abc457_g) | — | 45 度回転 |

### ABC458

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Chompers](https://atcoder.jp/contests/abc458/tasks/abc458_a) | — | — |
| [B Count Adjacent Cells](https://atcoder.jp/contests/abc458/tasks/abc458_b) | `四近傍` | — |
| [C C Stands for Center](https://atcoder.jp/contests/abc458/tasks/abc458_c) | — | — |
| [D Chalkboard Median](https://atcoder.jp/contests/abc458/tasks/abc458_d) | — | 優先度付きキュー（中央値の管理） |
| [E Count 123](https://atcoder.jp/contests/abc458/tasks/abc458_e) | `二項係数` ※ | — |
| [F Critical Misread](https://atcoder.jp/contests/abc458/tasks/abc458_f) | — | Aho–Corasick 法、行列累乗 |
| [G Children Yearn for the Evil Kindergarten](https://atcoder.jp/contests/abc458/tasks/abc458_g) | `答えで二分探索` | 状態数の少ない DP |

### ABC459

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Hell, World!](https://atcoder.jp/contests/abc459/tasks/abc459_a) | — | — |
| [B 459](https://atcoder.jp/contests/abc459/tasks/abc459_b) | — | — |
| [C Drop Blocks](https://atcoder.jp/contests/abc459/tasks/abc459_c) | — | — |
| [D Adjacent Distinct String](https://atcoder.jp/contests/abc459/tasks/abc459_d) | `頻度表` | — |
| [E Select from Subtrees](https://atcoder.jp/contests/abc459/tasks/abc459_e) | `二項係数` ※ | 木 DP |
| [F -1, +1](https://atcoder.jp/contests/abc459/tasks/abc459_f) | — | — |
| [G Golf 2](https://atcoder.jp/contests/abc459/tasks/abc459_g) | `最大公約数` | — |

### ABC460

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Mod While Positive](https://atcoder.jp/contests/abc460/tasks/abc460_a) | — | — |
| [B Two Rings](https://atcoder.jp/contests/abc460/tasks/abc460_b) | — | — |
| [C Sushi](https://atcoder.jp/contests/abc460/tasks/abc460_c) | `しゃくとり法` | — |
| [D Repeatedly Repainting](https://atcoder.jp/contests/abc460/tasks/abc460_d) | `四近傍` | 多始点 BFS |
| [E x + y ≡ x + y](https://atcoder.jp/contests/abc460/tasks/abc460_e) | `最大公約数`、`切り捨て除算`、`十進数の桁列` | — |
| [F Farthest Pair Query](https://atcoder.jp/contests/abc460/tasks/abc460_f) | — | 木の直径、セグメント木 |
| [G Vertex Flip Query](https://atcoder.jp/contests/abc460/tasks/abc460_g) | — | Static top tree |

### ABC461

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Armor](https://atcoder.jp/contests/abc461/tasks/abc461_a) | — | — |
| [B The Honest Woodcutters](https://atcoder.jp/contests/abc461/tasks/abc461_b) | — | 逆置換 |
| [C Variety](https://atcoder.jp/contests/abc461/tasks/abc461_c) | `降順ソート` | 別の列をキーにしたグループごとの最大/最小 |
| [D Count Subgrid Sum = K](https://atcoder.jp/contests/abc461/tasks/abc461_d) | `累積和`、`しゃくとり法` | — |
| [E E-liter](https://atcoder.jp/contests/abc461/tasks/abc461_e) | — | Fenwick 木 |
| [F Total Product is N](https://atcoder.jp/contests/abc461/tasks/abc461_f) | `約数列挙` | ナップサック DP |
| [G Graph Problem 2026](https://atcoder.jp/contests/abc461/tasks/abc461_g) | — | 最大流 |

### ABC462

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Secret Numbers](https://atcoder.jp/contests/abc462/tasks/abc462_a) | — | — |
| [B Gift](https://atcoder.jp/contests/abc462/tasks/abc462_b) | — | — |
| [C Not Covered Points](https://atcoder.jp/contests/abc462/tasks/abc462_c) | `累積最小値` | — |
| [D Accomplice](https://atcoder.jp/contests/abc462/tasks/abc462_d) | `いもす法` | — |
| [E Alternating Costs](https://atcoder.jp/contests/abc462/tasks/abc462_e) | — | — |
| [F More ABC](https://atcoder.jp/contests/abc462/tasks/abc462_f) | — | 状態数の少ない DP |
| [G Completely Wrong](https://atcoder.jp/contests/abc462/tasks/abc462_g) | `二項係数` ※、`包除原理`、`頻度表` | 畳み込み |

### ABC463

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A 16:9](https://atcoder.jp/contests/abc463/tasks/abc463_a) | — | — |
| [B Train Reservation](https://atcoder.jp/contests/abc463/tasks/abc463_b) | — | — |
| [C Tallest at the Moment](https://atcoder.jp/contests/abc463/tasks/abc463_c) | `下限境界` | 単調スタック |
| [D Maximize the Gap](https://atcoder.jp/contests/abc463/tasks/abc463_d) | `答えで二分探索` | 区間スケジューリング |
| [E Roads and Gates](https://atcoder.jp/contests/abc463/tasks/abc463_e) | `ダイクストラ法` ※ | 超頂点 |
| [F Senshuraku](https://atcoder.jp/contests/abc463/tasks/abc463_f) | — | — |
| [G Random Walk Distance](https://atcoder.jp/contests/abc463/tasks/abc463_g) | `二項係数` ※ | — |

### ABC464

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Decisive Battle](https://atcoder.jp/contests/abc464/tasks/abc464_a) | `出現回数` | — |
| [B Crop](https://atcoder.jp/contests/abc464/tasks/abc464_b) | `最小最大位置`、`右90度回転`（各辺を上にして調べる場合） | — |
| [C Plumage Palette](https://atcoder.jp/contests/abc464/tasks/abc464_c) | `頻度表` | — |
| [D Celester](https://atcoder.jp/contests/abc464/tasks/abc464_d) | — | 状態数の少ない DP |
| [E Fill-Rect Query](https://atcoder.jp/contests/abc464/tasks/abc464_e) | `二次元累積最大値` | — |
| [F Random Vault Heist](https://atcoder.jp/contests/abc464/tasks/abc464_f) | — | ナップサック DP、mod での確率（逆元） |
| [G Celester 2](https://atcoder.jp/contests/abc464/tasks/abc464_g) | — | — |

### ABC465

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Supermajority](https://atcoder.jp/contests/abc465/tasks/abc465_a) | — | — |
| [B Parking 2](https://atcoder.jp/contests/abc465/tasks/abc465_b) | — | — |
| [C Reverse Permutation](https://atcoder.jp/contests/abc465/tasks/abc465_c) | — | 両端キュー |
| [D X to Y](https://atcoder.jp/contests/abc465/tasks/abc465_d) | `切り捨て除算` | — |
| [E Digit Circus](https://atcoder.jp/contests/abc465/tasks/abc465_e) | — | 桁 DP |
| [F Sjeltzer?](https://atcoder.jp/contests/abc465/tasks/abc465_f) | — | 多次元累積和 |
| [G Sum of Mex of Mod of Linear](https://atcoder.jp/contests/abc465/tasks/abc465_g) | `座標圧縮`、`累積和` | — |

### ABC466

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Compromise](https://atcoder.jp/contests/abc466/tasks/abc466_a) | `最小最大値` | — |
| [B Representative Balls](https://atcoder.jp/contests/abc466/tasks/abc466_b) |  | 別の列をキーにしたグループごとの最大/最小 |
| [C Count Close Pairs](https://atcoder.jp/contests/abc466/tasks/abc466_c) | `しゃくとり法` | — |
| [D Placing Rooks](https://atcoder.jp/contests/abc466/tasks/abc466_d) | — | — |
| [E Range Flip](https://atcoder.jp/contests/abc466/tasks/abc466_e) | — | 状態数の少ない DP |
| [F Many Mod Calculation](https://atcoder.jp/contests/abc466/tasks/abc466_f) | — | 優先度付きキュー |
| [G Segment Sum Constraints](https://atcoder.jp/contests/abc466/tasks/abc466_g) | `累積和` | 重み付き Union-Find |

### ABC467

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Obesity](https://atcoder.jp/contests/abc467/tasks/abc467_a) | — | — |
| [B Keep the Change](https://atcoder.jp/contests/abc467/tasks/abc467_b) | — | — |
| [C Adjacent Sums (easy)](https://atcoder.jp/contests/abc467/tasks/abc467_c) | `非負の剰余` | — |
| [D Concentric Circles](https://atcoder.jp/contests/abc467/tasks/abc467_d) | — | — |
| [E Adjacent Sums (hard)](https://atcoder.jp/contests/abc467/tasks/abc467_e) | `非負の剰余` | — |
| [F Email Scheduling Optimization](https://atcoder.jp/contests/abc467/tasks/abc467_f) | `降順ソート` | クエリの先読み、セグメント木 |
| [G Many Sweets Problem](https://atcoder.jp/contests/abc467/tasks/abc467_g) | — | merge-sort tree |

### ABC468

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Maximal Value](https://atcoder.jp/contests/abc468/tasks/abc468_a) | `固定長スライド窓` | — |
| [B Corridor Watch](https://atcoder.jp/contests/abc468/tasks/abc468_b) | — | — |
| [C Between P and Q](https://atcoder.jp/contests/abc468/tasks/abc468_c) | `順列` | — |
| [D Pre-Palindrome](https://atcoder.jp/contests/abc468/tasks/abc468_d) | — | — |
| [E Sum of Average](https://atcoder.jp/contests/abc468/tasks/abc468_e) | `累積和` | — |
| [F Chmax](https://atcoder.jp/contests/abc468/tasks/abc468_f) | — | セグメント木 |
| [G Restricted Permutation](https://atcoder.jp/contests/abc468/tasks/abc468_g) | — | — |

### ABC469

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Train Car](https://atcoder.jp/contests/abc469/tasks/abc469_a) | — | — |
| [B Isolated Seats](https://atcoder.jp/contests/abc469/tasks/abc469_b) | `固定長スライド窓` | 番兵 |
| [C Cantrip](https://atcoder.jp/contests/abc469/tasks/abc469_c) | `出現位置表` | — |
| [D The Big Two](https://atcoder.jp/contests/abc469/tasks/abc469_d) | — | — |
| [E Pro Exam Eligibility](https://atcoder.jp/contests/abc469/tasks/abc469_e) | `答えで二分探索`、`累積和`、`累積最小値`、`しゃくとり法` | — |
| [F GCD Maximum Spanning Tree](https://atcoder.jp/contests/abc469/tasks/abc469_f) | — | Union-Find、調和級数の列挙 |
| [G K-nacci Operations](https://atcoder.jp/contests/abc469/tasks/abc469_g) | — | — |

### ABC470

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Fizz](https://atcoder.jp/contests/abc470/tasks/abc470_a) | — | — |
| [B Monocolor](https://atcoder.jp/contests/abc470/tasks/abc470_b) | `頻度表` | — |
| [C Inc, Dec, Xor](https://atcoder.jp/contests/abc470/tasks/abc470_c) | — | — |
| [D Inverse and Swap](https://atcoder.jp/contests/abc470/tasks/abc470_d) | — | 逆置換 |
| [E Concentration](https://atcoder.jp/contests/abc470/tasks/abc470_e) | — | 期待値 DP |
| [F Googol Swaps](https://atcoder.jp/contests/abc470/tasks/abc470_f) | — | Union-Find |
| [G ΣШX](https://atcoder.jp/contests/abc470/tasks/abc470_g) | — | — |

### ABC471

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Nine or Nein](https://atcoder.jp/contests/abc471/tasks/abc471_a) | — | — |
| [B Survey Tabulation](https://atcoder.jp/contests/abc471/tasks/abc471_b) | `頻度表` | — |
| [C Cookies and Greedy Takahashi](https://atcoder.jp/contests/abc471/tasks/abc471_c) | — | 順序付き集合 |
| [D Chargers](https://atcoder.jp/contests/abc471/tasks/abc471_d) | — | 優先度付きキュー |
| [E Sum of Square of Sum](https://atcoder.jp/contests/abc471/tasks/abc471_e) | — | mod での確率（逆元） |
| [F Concat (maximize)](https://atcoder.jp/contests/abc471/tasks/abc471_f) | — | 連結順のソート |
| [G Caeser Syllables](https://atcoder.jp/contests/abc471/tasks/abc471_g) | — | 畳み込み |

### ABC472

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A A](https://atcoder.jp/contests/abc472/tasks/abc472_a) | — | — |
| [B Break a Stick](https://atcoder.jp/contests/abc472/tasks/abc472_b) | `累積和` | — |
| [C On a Diet](https://atcoder.jp/contests/abc472/tasks/abc472_c) | `固定長スライド窓` | — |
| [D Bomber Mad](https://atcoder.jp/contests/abc472/tasks/abc472_d) | — | 多始点 BFS |
| [E Odd Cycle](https://atcoder.jp/contests/abc472/tasks/abc472_e) | — | 二部グラフの彩色 |
| [F Centroid of a Slice](https://atcoder.jp/contests/abc472/tasks/abc472_f) | `繰り返し`（2 周）、`累積和` | — |
| [G Cascading Grid](https://atcoder.jp/contests/abc472/tasks/abc472_g) | — | 最小カット |

### ABC473

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Second Half Sum](https://atcoder.jp/contests/abc473/tasks/abc473_a) | `総和` | — |
| [B Old Maid](https://atcoder.jp/contests/abc473/tasks/abc473_b) | `頻度表` | — |
| [C Change Schools](https://atcoder.jp/contests/abc473/tasks/abc473_c) | `頻度表`、`条件を満たす個数` | — |
| [D Coefficient Stair](https://atcoder.jp/contests/abc473/tasks/abc473_d) | — | 候補の全列挙 |
| [E K-Divisible Subarrays](https://atcoder.jp/contests/abc473/tasks/abc473_e) | `累積和`、`非負の剰余` | 区間スケジューリング |
| [F A/AB Insertion](https://atcoder.jp/contests/abc473/tasks/abc473_f) | `累積和` | 遅延セグメント木 |
| [G Wipeout](https://atcoder.jp/contests/abc473/tasks/abc473_g) | — | — |

### ABC474

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Not X](https://atcoder.jp/contests/abc474/tasks/abc474_a) | — | — |
| [B Exit Order](https://atcoder.jp/contests/abc474/tasks/abc474_b) | `切り上げ除算` | — |
| [C Remove and Append](https://atcoder.jp/contests/abc474/tasks/abc474_c) | — | クエリの逆順処理 |
| [D Outweigh](https://atcoder.jp/contests/abc474/tasks/abc474_d) | — | — |
| [E One Time Coupon](https://atcoder.jp/contests/abc474/tasks/abc474_e) | `降順ソート` | — |
| [F Increment All Divisors](https://atcoder.jp/contests/abc474/tasks/abc474_f) | — | 調和級数の列挙 |
| [G LRUD Moving 2](https://atcoder.jp/contests/abc474/tasks/abc474_g) | — | — |

### ABC475

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A mnclr](https://atcoder.jp/contests/abc475/tasks/abc475_a) | — | — |
| [B Change](https://atcoder.jp/contests/abc475/tasks/abc475_b) | `切り上げ除算`、`切り捨て除算` | — |
| [C Walk the Line](https://atcoder.jp/contests/abc475/tasks/abc475_c) | `累積和`、`しゃくとり法` | — |
| [D Alphametic Prime](https://atcoder.jp/contests/abc475/tasks/abc475_d) | `素数列挙` | — |
| [E Quiz Competition: Qualifiers](https://atcoder.jp/contests/abc475/tasks/abc475_e) | — | Trie |
| [F Rectangle Filling](https://atcoder.jp/contests/abc475/tasks/abc475_f) | — | — |
| [G Has Many Divisors](https://atcoder.jp/contests/abc475/tasks/abc475_g) | — | 候補の全列挙 |

### ABC476

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Appender](https://atcoder.jp/contests/abc476/tasks/abc476_a) | — | — |
| [B Wild Card](https://atcoder.jp/contests/abc476/tasks/abc476_b) | — | — |
| [C Third Largest Number](https://atcoder.jp/contests/abc476/tasks/abc476_c) | — | — |
| [D Automat](https://atcoder.jp/contests/abc476/tasks/abc476_d) | `累積和`、`上限境界`、`しゃくとり法` | — |
| [E Min-Max Swap](https://atcoder.jp/contests/abc476/tasks/abc476_e) | — | セグメント木 |
| [F Chebyshev Cafe](https://atcoder.jp/contests/abc476/tasks/abc476_f) | `二次元累積和` | 斜め方向のいもす法 |
| [G Increasing Popcount](https://atcoder.jp/contests/abc476/tasks/abc476_g) | — | — |

### ABC477

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Traffic Light](https://atcoder.jp/contests/abc477/tasks/abc477_a) | — | — |
| [B Standing Outliers](https://atcoder.jp/contests/abc477/tasks/abc477_b) | — | — |
| [C Range Search Query](https://atcoder.jp/contests/abc477/tasks/abc477_c) | `累積和` | — |
| [D Masking Tape](https://atcoder.jp/contests/abc477/tasks/abc477_d) | — | クエリの逆順処理 |
| [E Wheel Distance](https://atcoder.jp/contests/abc477/tasks/abc477_e) | `累積和`、`ダイクストラ法` ※ | — |
| [F Count Cells in a Window](https://atcoder.jp/contests/abc477/tasks/abc477_f) | — | クエリの先読み、Fenwick 木 |
| [G Frequency Query on Tree](https://atcoder.jp/contests/abc477/tasks/abc477_g) | — | Mo's algorithm、オイラーツアー |

### ABC478

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Grapes](https://atcoder.jp/contests/abc478/tasks/abc478_a) | `切り捨て除算` | — |
| [B Topping](https://atcoder.jp/contests/abc478/tasks/abc478_b) | `組合せ` | — |
| [C Sort Subarray](https://atcoder.jp/contests/abc478/tasks/abc478_c) | `初出位置`、`最終出現位置` | — |
| [D Range Set Insertion Query](https://atcoder.jp/contests/abc478/tasks/abc478_d) | — | イベントソート |
| [E lt and le](https://atcoder.jp/contests/abc478/tasks/abc478_e) | — | 強連結成分分解 |
| [F Min-First Search](https://atcoder.jp/contests/abc478/tasks/abc478_f) | — | 単調スタック |
| [G Division Point Hull](https://atcoder.jp/contests/abc478/tasks/abc478_g) | — | 分割統治 |

### ABC479

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Odd Index Sum](https://atcoder.jp/contests/abc479/tasks/abc479_a) | `間引き`、`総和` | — |
| [B Longest Rainy Streak](https://atcoder.jp/contests/abc479/tasks/abc479_b) | `ランレングス圧縮` | — |
| [C Bento Packing](https://atcoder.jp/contests/abc479/tasks/abc479_c) | `全部分集合` | — |
| [D Back and Forth Distance](https://atcoder.jp/contests/abc479/tasks/abc479_d) | `累積最小値` | — |
| [E Cut and Add](https://atcoder.jp/contests/abc479/tasks/abc479_e) | — | BFS 順、部分木のサイズ |
| [F Narrow Passage](https://atcoder.jp/contests/abc479/tasks/abc479_f) | — | Fenwick 木（転倒数） |
| [G Tuning](https://atcoder.jp/contests/abc479/tasks/abc479_g) | — | — |

### ABC480

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A ADjacent](https://atcoder.jp/contests/abc480/tasks/abc480_a) | — | — |
| [B Invalid Vote](https://atcoder.jp/contests/abc480/tasks/abc480_b) | — | — |
| [C Self-Stopping Shower](https://atcoder.jp/contests/abc480/tasks/abc480_c) | `座標圧縮`、`いもす法`、`切り上げ除算` | — |
| [D Concatenation of Prefixes](https://atcoder.jp/contests/abc480/tasks/abc480_d) | `累積和`、`上限境界` | — |
| [E Product-Bounded Arithmetic Sequences](https://atcoder.jp/contests/abc480/tasks/abc480_e) | `答えで二分探索` | — |
| [F Cake Cutting](https://atcoder.jp/contests/abc480/tasks/abc480_f) | — | — |
| [G Zonal Score Minimization](https://atcoder.jp/contests/abc480/tasks/abc480_g) | — | 遅延セグメント木、単調スタック |

### ABC481

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Digits of A+B](https://atcoder.jp/contests/abc481/tasks/abc481_a) | — | — |
| [B Polyline](https://atcoder.jp/contests/abc481/tasks/abc481_b) | `出現回数`、`隣接ペア` | — |
| [C Bank Accounts](https://atcoder.jp/contests/abc481/tasks/abc481_c) | — | — |
| [D Autopilot](https://atcoder.jp/contests/abc481/tasks/abc481_d) | `ダイクストラ法` ※ | 01-BFS |
| [E Most Brilliant Starry Sky](https://atcoder.jp/contests/abc481/tasks/abc481_e) | `繰り返し`（2 周） | 偏角ソート |
| [F Evil Shortest Path](https://atcoder.jp/contests/abc481/tasks/abc481_f) | — | — |
| [G Half-Baked](https://atcoder.jp/contests/abc481/tasks/abc481_g) | — | 形式的冪級数 |

### ABC482

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Nigiri](https://atcoder.jp/contests/abc482/tasks/abc482_a) | `出現回数` | — |
| [B Blank Bingo](https://atcoder.jp/contests/abc482/tasks/abc482_b) | — | — |
| [C Band Count](https://atcoder.jp/contests/abc482/tasks/abc482_c) | `下限境界`、`上限境界` | — |
| [D Wannabe Zombie](https://atcoder.jp/contests/abc482/tasks/abc482_d) | — | — |
| [E Diameter Endpoint Colors](https://atcoder.jp/contests/abc482/tasks/abc482_e) | — | 木の直径 |
| [F Mod M Divisor](https://atcoder.jp/contests/abc482/tasks/abc482_f) | `素因数分解` | BFS（最短距離） |
| [G Degree Harmony 2](https://atcoder.jp/contests/abc482/tasks/abc482_g) | — | 乱択 |

### ABC483

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Double-Sided Printing](https://atcoder.jp/contests/abc483/tasks/abc483_a) | `切り上げ除算` | — |
| [B Flip Card Stack](https://atcoder.jp/contests/abc483/tasks/abc483_b) | — | — |
| [C Second Choice Election](https://atcoder.jp/contests/abc483/tasks/abc483_c) | `頻度表` | — |
| [D Glitchy Robot](https://atcoder.jp/contests/abc483/tasks/abc483_d) | `累積和`、`累積最大値`、`累積最小値` | — |
| [E Typo Pairs](https://atcoder.jp/contests/abc483/tasks/abc483_e) | `包除原理` | — |
| [F Sum of Mod of Linear](https://atcoder.jp/contests/abc483/tasks/abc483_f) | `切り捨て除算` | 調和級数の列挙 |
| [G Qualification](https://atcoder.jp/contests/abc483/tasks/abc483_g) | `二項係数` ※ | mod での確率（逆元） |

### ABC484

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Chocolate Bar Count](https://atcoder.jp/contests/abc484/tasks/abc484_a) | — | — |
| [B Nineball](https://atcoder.jp/contests/abc484/tasks/abc484_b) | `頻度表` | — |
| [C Move One Card](https://atcoder.jp/contests/abc484/tasks/abc484_c) | `巡回シフト`、`初出位置`、`最終出現位置` | — |
| [D Move One Card Left](https://atcoder.jp/contests/abc484/tasks/abc484_d) | `巡回シフト` | — |
| [E Subsegment Sum Finder](https://atcoder.jp/contests/abc484/tasks/abc484_e) | `累積和`、`座標圧縮` | Fenwick 木 |
| [F Make them monochrome](https://atcoder.jp/contests/abc484/tasks/abc484_f) | — | セグメント木 |
| [G Wildcard Construction](https://atcoder.jp/contests/abc484/tasks/abc484_g) | — | オートマトン |

### ABC485

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Same Side](https://atcoder.jp/contests/abc485/tasks/abc485_a) | — | — |
| [B Faucets and Drains](https://atcoder.jp/contests/abc485/tasks/abc485_b) | — | — |
| [C Different Neighbor](https://atcoder.jp/contests/abc485/tasks/abc485_c) | `ランレングス圧縮` | — |
| [D ABC\|ABC\|ABC](https://atcoder.jp/contests/abc485/tasks/abc485_d) | `しゃくとり法` | — |
| [E Colorful Route](https://atcoder.jp/contests/abc485/tasks/abc485_e) | — | 状態の BFS |
| [F Big Bridge](https://atcoder.jp/contests/abc485/tasks/abc485_f) | — | ナップサック DP |
| [G Similar Adjacent Subarrays](https://atcoder.jp/contests/abc485/tasks/abc485_g) | — | Suffix Array、Sparse Table |

### ABC486

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Phonetic Alphabet](https://atcoder.jp/contests/abc486/tasks/abc486_a) | — | — |
| [B Player Substitution](https://atcoder.jp/contests/abc486/tasks/abc486_b) | — | — |
| [C Skip Lighting](https://atcoder.jp/contests/abc486/tasks/abc486_c) | — | — |
| [D Monsters](https://atcoder.jp/contests/abc486/tasks/abc486_d) | — | 状態数の少ない DP |
| [E Increasing Walk](https://atcoder.jp/contests/abc486/tasks/abc486_e) | — | — |
| [F Increasing Diversity](https://atcoder.jp/contests/abc486/tasks/abc486_f) | `降順ソート` | — |
| [G Automaton Testing](https://atcoder.jp/contests/abc486/tasks/abc486_g) | — | 最小費用流 |

### ABC487

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A Inch](https://atcoder.jp/contests/abc487/tasks/abc487_a) | — | — |
| [B D/vided by 2](https://atcoder.jp/contests/abc487/tasks/abc487_b) | — | — |
| [C Melonpan](https://atcoder.jp/contests/abc487/tasks/abc487_c) | `四近傍` | — |
| [D Two stamps](https://atcoder.jp/contests/abc487/tasks/abc487_d) | — | — |
| [E D//v//sible](https://atcoder.jp/contests/abc487/tasks/abc487_e) | `最大公約数` | — |
| [F Uninchet](https://atcoder.jp/contests/abc487/tasks/abc487_f) | — | 木 DP |
| [G D///v///s///ble](https://atcoder.jp/contests/abc487/tasks/abc487_g) | `答えで二分探索` | — |

### ABC488

| 問題 | 適用できているところ | 抽出できそうなところ |
|---|---|---|
| [A AB](https://atcoder.jp/contests/abc488/tasks/abc488_a) | — | — |
| [B Abstract](https://atcoder.jp/contests/abc488/tasks/abc488_b) | `重複除去` | — |
| [C Swap to Gather 2](https://atcoder.jp/contests/abc488/tasks/abc488_c) | `累積和` | — |
| [D Moving Rooms](https://atcoder.jp/contests/abc488/tasks/abc488_d) | — | functional graph の閉路検出 |
| [E High Average Segments](https://atcoder.jp/contests/abc488/tasks/abc488_e) | `答えで二分探索`、`累積和`、`転倒数`（全組数から引く） | — |
| [F Visible Numbers](https://atcoder.jp/contests/abc488/tasks/abc488_f) | — | — |
| [G Simple Math ?](https://atcoder.jp/contests/abc488/tasks/abc488_g) | — | floor sum、連分数 |
