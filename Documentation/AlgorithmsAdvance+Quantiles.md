# 総数を計算せず、直積の分位点を取り出す

全体の半分、3 分の 1 などの位置を指定する。辞書順に T 件の結果があるとき、下から p/q の位置を **1 始まりの ceil(pT/q) 番目** とする。結果の各桁は 0 始まり。p と q は正の整数で p ≤ q とする。

| 並べる列 | 操作 | 例 |
| --- | --- | --- |
| 全ての軸から一つずつ選ぶ | `productQuantile` | [ARC047 C](https://atcoder.jp/contests/arc047/tasks/arc047_c) の順列の各段で何番目の候補を使うか |
| 全ての異なる非空接頭辞を一度ずつ含める | `productPrefixQuantile` | [ARC084 E](https://atcoder.jp/contests/arc084/tasks/arc084_c) の長さ 1 から N までの列の中央値 |

```swift
import AlgorithmsAdvance

let widths = [3, 3]
print(productQuantile(widths, numerator: 1, denominator: 2)!)        // [1, 1]
print(productPrefixQuantile(widths, numerator: 1, denominator: 2)!)  // [1, 0]
```

固定長では 9 件中の 5 番目を選ぶ。長さ 1 も含めると、先頭から `[0], [0,0], [0,1], [0,2], [1], [1,0]` と並び、12 件中の 6 番目は `[1,0]` になる。

## 総数の代わりに分子を引き継ぐ

幅 w の段には同じ件数の枝が w 本ある。p/q を含む枝を選んだら、その枝の中での位置を再び分母 q で表す。Swift では次の 2 行が一段に相当する。

```swift
let (digit, remainder) = (p * w - 1).quotientAndRemainder(dividingBy: q)
let next = remainder + 1
```

割る前に 1 を引くと、ちょうど境界に来たときは左の枝の最後を選ぶ。例えば 4 本の枝の半分は、0 始まりの枝 1 の最後になる。[実装](../Sources/AlgorithmsAdvance/Ranking/ProductQuantile.swift)では乗算の前に Int128 に変換し、分子だけを `maybeTransduce` で次の段へ渡す。返す桁が出力で、分子が状態になる。

ARC047 C の順列では幅を N, N−1, …, 1 とする。N = 4、K = 3 なら全 24 通りの 8 番目を選ぶ。

```swift
let digits = productQuantile((1...4).reversed(), numerator: 1, denominator: 3)!
print(digits)  // [1, 0, 1, 0]
```

未使用の値を小さい順に並べ、各桁の位置から一つずつ取り出すと `[2, 1, 4, 3]` になる。[順位による削除の例](../Tests/ExperimentalTests/ContestReview/RelativeRanksTests.swift)では、未使用を 1、使用済みを 0 にして SegTree の `max_right` で探す。復元まで含めた時間計算量は O(N log N)。

## 全ての長さを混ぜたときの補正

長さ i の列の総数を Tᵢ とする。固定長の答えの先頭 i 桁は、長さ i だけを並べたときの ceil(pTᵢ/q) 番目になる。各接頭辞が同じ数の続きを持つからだ。

最長の答えまでに現れる列の数を長さ別に数えると、各長さの順位の和になる。接頭辞自身はその全ての子孫より先に並ぶ。求めたい順位との差は次のとおり。

$$
\sum_i \left\lceil \frac{p T_i}{q} \right\rceil -
\left\lceil \frac{p \sum_i T_i}{q} \right\rceil
= \left\lfloor \frac{\sum_i (q-r_i)}{q} \right\rfloor
$$

ここで rᵢ は i 段目の処理直後の分子で、1 以上 q 以下。pTᵢ を q で割った余りが 0 のときは q と表す。実際、一段の更新式は p × w = digit × q + next を保つので、段を進めるたびにこの余りが得られる。したがって q−rᵢ は、各長さで切り上げた誤差の q 倍になる。

例の幅 [3, 3] では長さ別に数えた順位は 2 と 5 で、和は 7。全体の順位は 6 なので、固定長の答えから一つだけ戻る。

| 末尾の桁 | 辞書順で直前の列 |
| --- | --- |
| 0 | 末尾を取り除いた親 |
| 1 以上 | 末尾を 1 減らし、残りの各桁を最大値で埋めた列 |

n 段なら戻る回数は n−1 以下。埋め直す桁数の合計は、それまでに削った桁数以下なので、両 API とも時間計算量は O(n)。空の直積は空列 1 件で、非空接頭辞は 0 件になる。

## 適用範囲

各段の幅は正で、同じ段の全ての入口で共通とする。順列のように候補の内容が違っても、同じ段で枝の件数がそろえば候補番号に適用できる。候補の先にある件数が異なる組合せには、そのまま使えない。途中の特定の長さだけを除く場合も、直前の列を求める手順が変わる。

[検算](../Tests/AlgorithmsAdvanceTests/Ranking/ProductQuantileTests.swift)では幅 1〜3、深さ 1〜5、分母 1〜9 の全 16,335 通りを、全列を混ぜて辞書順に並べた結果と比較した。幅 1 と幅 300,000 ではそれぞれ 300,000 段も確認した。
