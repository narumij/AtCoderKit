# CheatTests

競プロで何度も書く処理を、日本語の名前で呼び出せるようにしています。例えば、連続する同じ値を数えるときは次のように書けます。

```swift
let a = [1, 1, 3, 1]
let runs = a.ランレングス圧縮()  // [(1, 2), (3, 1), (1, 1)]
```

日本語名は補完で探せます。非推奨の警告に表示される英語名へは、Fix-it がある場合はそのまま置換できます。表には式を書き換える例も含めました。

この一覧はテストターゲット内の試作です。英語名にもここで定義した関数があります。提出するときは各節のリンクから実装と依存先を確認してください。


## 盤面とグラフ

[GridAndGraph.swift](GridAndGraph.swift) · [八近傍](Enumeration.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `g.転置()` | `g.transposed()` | 行と列を入れ替える |
| `g.右90度回転()` | `g.rotatedClockwise()` | 時計回りに回す |
| `g.左90度回転()` | `g.rotatedCounterclockwise()` | 反時計回りに回す |
| `四近傍()` | `fourNeighborOffsets()` | 上下左右の移動量 |
| `八近傍()` | `eightNeighborOffsets()` | 斜めも含む移動量 |
| `隣接リスト(count: n, edges: edges, directed: false)` | `adjacencyList(count: n, edges: edges, directed: false)` | 頂点は0始まり。有向ならtrue |

## 全点対最短路

[WarshallFloyd.swift](WarshallFloyd.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `ワーシャルフロイド法(d, infinity: inf)` | `warshallFloyd(d, infinity: inf)` | 全頂点を経由候補にした距離行列 |
| `ワーシャルフロイド法の各段階(d, infinity: inf)` | `warshallFloydStages(d, infinity: inf)` | 経由候補を増やす途中の距離行列 |

## 全探索と順列

[Enumeration.swift](Enumeration.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `直積(a, b)` | `product(a, b)` | 2列から1個ずつ選ぶ |
| `a.組合せ(ofCount: k)` | `a.combinations(ofCount: k)` | 要素をk個選ぶ |
| `a.組合せ(ofCount: 0...)` | `a.combinations(ofCount: 0...)` | 値の全部分集合を列挙する。空集合を除くなら `1...` |
| `a.全ペア()` | `a.pairs()` | 異なる位置の2要素をタプルで返す |
| `a.添字の組合せ(ofCount: k)` | `a.indexCombinations(ofCount: k)` | 同じ値を位置で区別する |
| `a.全部分集合()` | `a.allSubsets()` | 空集合を含む添字の組 |
| `a.ビット全探索()` | `a.bitMasks()` | 部分集合を整数で列挙する |
| `mask.部分マスク列挙()` | `mask.submasks()` | mask自身から0まで |
| `a.全連続部分列()` | `a.allSubarrays()` | 空を除き短い順に列挙する |
| `a.順列()` | `a.permutations()` | 同じ値も別の位置として並べる |
| `a.重複順列(ofCount: k)` | `a.repeatedPermutations(ofCount: k)` | 同じ位置を繰り返し選べる長さ k の列を列挙する |
| `a.重複を除いた順列()` | `a.uniquePermutations()` | 同じ並びを一度だけ返す |
| `p.逆順列()` | `p.inversePermutation()` | 0始まりの順列の逆写像 |
| `a.円環の隣接ペア()` | `a.circularAdjacentPairs()` | 末尾と先頭も組にする |
| `a.包除原理(intersectionSize)` | `a.inclusionExclusion(intersectionSize)` | 共通部分の個数から和集合の個数を求める |

## 個数と判定

[Counting.swift](Counting.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.条件を満たす個数(where: ok)` | `a.count(where: ok)` | 条件に合う要素を数える |
| `a.出現回数(x)` | `a.count(x)` | xだけを数える |
| `a.頻度表()` | `a.frequencies()` | 値ごとの個数を求める |
| `a.回文判定()` | `a.isPalindrome()` | 前後から読んで同じか調べる |

## 連続する値

[RunLengthEncoding.swift](RunLengthEncoding.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.ランレングス圧縮()` | `a.runLengthEncoded()` | 連続する同じ値を値と個数の組にする |

## 位置と順序

[Positions.swift](Positions.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.出現位置表()` | `a.positions()` | 値ごとに添字をすべて集める |
| `a.初出位置()` | `a.firstPositions()` | 値ごとの最初の添字 |
| `a.最終出現位置()` | `a.lastPositions()` | 値ごとの最後の添字 |
| `a.最小最大位置()` | `a.minAndMaxIndices()` | 最小値と最大値の添字 |
| `a.重複除去()` | `a.uniqued()` | 初出順に一度ずつ取り出す |
| `a.座標圧縮()` | `a.compressedRanks()` | 同じ値に同じ順位を付ける。最小は0 |
| `a.単調非減少区間()` | `a.nondecreasingRuns()` | 値が小さくなるところで区切る |
| `a.転倒数()` | `a.inversionCount()` | 左の値が右より大きい組の数 |

## 列の操作

[CollectionOperations.swift](CollectionOperations.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `ローリングハッシュ(s.utf8)` | `RollingHash(s.utf8)` | [連続部分列のハッシュ](../../Sources/AtCoderAdditionals/RollingHash.swift)をバイト単位の範囲で求める |
| `a.連番付き列挙()` | `a.enumerated()` | スライスでも0から数える |
| `a.添字付き列挙()` | `a.indexed()` | 元の添字で要素を参照する |
| `a.隣接ペア()` | `a.adjacentPairs()` | 隣り合う2要素を組にする |
| `a.固定長スライド窓(ofCount: k)` | `a.windows(ofCount: k)` | 長さkの窓を1つずつずらす |
| `a.分割(ofCount: k)` | `a.chunks(ofCount: k)` | k個ずつ区切る。最後はk個未満でもよい |
| `a.繰り返し(times: k)` | `a.cycled(times: k)` | 列全体をk回繰り返す |
| `a.間引き(by: k)` | `a.striding(by: k)` | 先頭からk刻みで拾う |
| `a.末尾の連続部分(while: ok)` | `a.suffix(while: ok)` | 末尾から条件が続く範囲を取る |
| `a.二分割(by: ok)` | `a.partitioned(by: ok)` | 条件が偽の列と真の列を返す |
| `a.安定二分割(by: ok)` | `a.stablePartition(by: ok)` | 順序を保って元の列を並べ替え、境界を返す |
| `a.巡回シフト(toStartAt: i)` | `a.rotate(toStartAt: i)` | 添字iの要素が先頭になるように並べ替える |
| `a.最小最大値()` | `a.minAndMax()` | 空ならnil |
| `a.上位(count: k)` | `a.max(count: k)` | 大きい方からk個を選び昇順で返す |
| `a.下位(count: k)` | `a.min(count: k)` | 小さい方からk個を選び昇順で返す |
| `a.全要素一致判定()` | `a.allEqual()` | すべて同じ値か調べる |
| `a.降順ソート()` | `a.sorted(by: >)` | 大きい順に並べる |

## 累積と差分

[PrefixReductions.swift](PrefixReductions.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.累積和()` | `a.prefixSum()` | 先頭に0を置く。区間和は `s[r] - s[l]` |
| `a.累積XOR()` | `a.prefixXOR()` | 先頭に0を置く。区間XORは `s[r] ^ s[l]` |
| `a.累積最小値()` | `a.prefixMinima()` | 各位置までの最小値 |
| `a.累積最大値()` | `a.prefixMaxima()` | 各位置までの最大値 |
| `a.隣接差分()` | `a.adjacentDifferences()` | 次の値から手前の値を引く |
| `二次元累積和(g)` | `prefixSum(g)` | 長方形の和を求める準備 |
| `三次元累積和(v)` | `prefixSum(v)` | 直方体の和を求める準備 |
| `p.ダブリング(levels: k)` | `p.doublingTable(levels: k)` | 第i行に2のi乗回後の移動先を並べる |

## 区間の更新と集計

[RangeQueries.swift](RangeQueries.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `いもす法(ranges, count: n)` | `imos(ranges, count: n)` | 各半開区間に1を足す |
| `いもす法(updates, count: n)` | `imos(updates, count: n)` | `(区間, 加算値)` を渡す |
| `二次元いもす法(rects, height: h, width: w)` | `imos(rects, height: h, width: w)` | 各長方形に1を足す |
| `二次元いもす法(updates, height: h, width: w)` | `imos(updates, height: h, width: w)` | `(行範囲, 列範囲, 加算値)` を渡す |
| `a.区間外の最大値()` | `a.maximumOutsideRange()` | 範囲を渡すと外側の最大値を返す関数を作る |

## 二分探索と最長増加部分列

[Search.swift](Search.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.下限境界(x)` | `a.bisectLeft(x)` | 昇順で最初にx以上になる位置 |
| `a.上限境界(x)` | `a.bisectRight(x)` | 昇順で最初にxを超える位置 |
| `a.答えで二分探索(where: ok)` | `a.partitioningIndex(where: ok)` | 偽から真に切り替わる最初の位置 |
| `a.最長増加部分列長()` | `a.lisLength()` | 狭義単調増加のLIS長 |

## 2列の動的計画法

[SequenceDP.swift](SequenceDP.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.最長共通部分列の長さ(b)` | `a.lcsLength(b)` | 順序を保って両方から選べる最大の長さ |
| `a.編集距離(to: b)` | `a.editDistance(to: b)` | 挿入・削除・置換を各1回と数える |
| `a.編集距離1以下(to: b)` | `a.isWithinOneEdit(of: b)` | 挿入・削除・置換の1回以内で一致するかを線形時間で調べる |

## ゲーム

[Grundy.swift](Grundy.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.最小除外数()` | `a.mex()` | 含まれない最小の非負整数 |
| `グランディ数(upTo: n, next)` | `grundy(upTo: n, next)` | 各状態から移れる、番号の小さい状態を返す関数を渡す |

## 整数と集計

[Arithmetic.swift](Arithmetic.swift)

| 日本語で書く | 英語で書く | 使い分け |
|---|---|---|
| `a.総和()` | `a.reduce(0, +)` | 空なら0 |
| `a.総積()` | `a.reduce(1, *)` | 空なら1 |
| `切り上げ除算(n, d)` | `ceil(n, d)` | 商を正の無限大側に丸める |
| `切り捨て除算(n, d)` | `floor(n, d)` | 商を負の無限大側に丸める |
| `非負の剰余(n, d)` | `mod(n, d)` | 例えば `mod(-7, 3) == 2` |
| `最大公約数(a, b)` | `gcd(a, b)` | 2数のGCD |
| `最小公倍数(a, b)` | `lcm(a, b)` | 2数のLCM |
| `繰り返し二乗法(x, n, m)` | `pow_mod(x, n, m)` | xのn乗をmで割った余り |
| `n.約数列挙()` | `n.divisors()` | 約数を昇順で返す |
| `n.素因数分解()` | `n.primeFactors()` | 素因数と指数の組 |
| `n.素数判定` | `n.isPrime` | [素数かを判定する](../../Sources/AtCoderAdditionals/Primes.swift)。1以下は false |
| `素数列挙(upTo: n)` | `primes(upTo: n)` | n以下の素数を列挙する |
| `n.整数平方根()` | `n.integerSquareRoot()` | 平方根の整数部分 |
| `n.桁和()` | `n.digitSum()` | 十進表記の各桁の和 |
| `n.二進数の桁列()` | `n.binaryDigits()` | 上位桁から並べる |
| `n.十進数の桁列()` | `n.decimalDigits()` | 上位桁から並べる |
| `[Int](n, 基数: b, 最小桁数: w)` | `[Int](n, radix: b, minimumWidth: w)` | 各桁の数値 |
| `[Character](n, 基数: b, 最小桁数: w)` | `[Character](n, radix: b, minimumWidth: w)` | 各桁の文字 |
| `[UInt8](n, 基数: b, 最小桁数: w)` | `[UInt8](n, radix: b, minimumWidth: w)` | 各桁のASCIIコード |
| `String(n, 基数: b, 最小桁数: w)` | `String(n, radix: b, minimumWidth: w)` | 先頭を0で埋めた文字列 |
| `Int(桁列: a, 基数: b)` | `Int(digits: a, radix: b)` | 上位桁から整数に戻す。下位桁が先なら `a.reversed()` を渡す |
| `n.二で割れるだけ割る()` | `n.oddPart()` | 2の因子を取り除く |

## 実験先への案内

[Experimental.swift](Experimental.swift) の次の名前は、補完から実装先を見つけるための目印です。呼び出すと `fatalError` で停止します。

| 補完名 | 実装先 |
|---|---|
| `二項係数()` | [Binomial.swift](../ExperimentalTests/Binomial.swift) |
| `ダイクストラ法()` | [Dijkstra.swift](../ExperimentalTests/Dijkstra.swift) |
| `クラスカル法()` | [Kruskal.swift](../ExperimentalTests/Kruskal.swift) |

## 検討中

次の3件は `#if false` で無効にしています。

- [グループごとの最小最大値](CollectionOperations.swift)
- [しゃくとり法](PrefixReductions.swift)
- [二次元累積最大値](PrefixReductions.swift)
