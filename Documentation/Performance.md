# AtCoder で使う Swift の性能検証

## 文字列の prefix と suffix

**短い末尾を何度も取る場合は、呼び出し元のジェネリック制約を確かめる。** 同じ `String` を同じ長さで切っても、関数の宣言によって実行時間が変わった。

文字列の計測環境は Apple M1、Swift 6.4.2、`-O -whole-module-optimization -swift-version 6 -DONLINE_JUDGE`。時間はすべて ms。ウォームアップ1回の後に3回測り、中央値を掲載した。

### 末尾の 1〜64 文字だけを読む

```swift
func tail<C: Collection>(_ s: C, _ k: Int) -> C.SubSequence {
    s.suffix(k)
}

func tailFromEnd<C: BidirectionalCollection>(_ s: C, _ k: Int) -> C.SubSequence {
    s.suffix(k)
}
```

ASCII 小文字の文字列を使い、k を 1 から 64 まで変える操作を4周した。表は256回の合計。切り出した部分列の内側の端（prefix の末尾、suffix の先頭）を1文字読み、ASCII 値の総和を元のバイト列と照合した。

| 操作 | 入力長 | String に直接 | C: Collection | C: BidirectionalCollection |
|---|---:|---:|---:|---:|
| prefix | 2万 | 0.044 | 0.044 | 0.045 |
| prefix | 20万 | 0.041 | 0.041 | 0.043 |
| suffix | 2万 | 0.037 | 19.18 | 0.036 |
| suffix | 20万 | 0.033 | 190.92 | 0.035 |

手元の Swift 標準ライブラリでは、`Collection.suffix` は `count` を求めてから、先頭から `max(0, count - k)` だけ進む。文字数の取得も移動も、String では文字列の長さに応じた時間がかかる。`BidirectionalCollection.suffix` は末尾から最大 k 文字戻る。どちらの実装を呼ぶかは、関数本体で使える制約に左右される。

通常の最適化でも上の差が残った。比較のため両関数に `@inline(never)` を付けても、20万文字の suffix は順に 185.52 ms と 0.033 ms だった。短い prefix では同様の差は見られなかった。

### 長さを変えて切り出す場合

同じ20万文字を5通りで表した。Substring は両端に1文字ずつ付けた別の文字列から、その両端を除いたもの。長さ k は 1 から 199,219 までほぼ等間隔の256種類を順不同で使った。各回に読むのは上と同じ1文字。部分列の内容を丸ごとコピーする時間は含まない。

| 表現 | prefix(k) | 先頭から境界を計算して切る | suffix(k) | 末尾から境界を計算して切る |
|---|---:|---:|---:|---:|
| String | 60.69 | 60.66 | 40.59 | 32.77 |
| Substring | 83.27 | 76.35 | 148.05 | 146.31 |
| [Character] | 0.0029 | 0.0025 | 0.0028 | 0.0028 |
| String.UTF8View | 0.0026 | 0.0013 | 0.0026 | 0.0013 |
| [UInt8] | 0.0003 | 0.0002 | 0.0003 | 0.0003 |

境界を毎回計算した列では、次の式を使った。ここでは 1 ≤ k ≤ 文字数。範囲外の k も受け付ける `prefix` や `suffix` の一般的な代用にはならない。

```swift
let left = s.index(s.startIndex, offsetBy: k)
let right = s.index(s.endIndex, offsetBy: -k)
let head = s[..<left]
let tail = s[right...]
```

同じ String で境界の Index を事前に求めておくと、256回の切り出しと読み取りは先頭側 0.010 ms、末尾側 0.007 ms だった。事前計算の時間は含まない。同じ位置を繰り返し使うなら Index を保存できる。毎回新しい位置を求めるなら、範囲添字に書き換えるだけでは移動の費用が残る。

### 同じ文字列で Swift Algorithms を使う

| 表現 | 隣接ペア | 幅32の窓 | 連続区間 | 境界探索256回 |
|---|---:|---:|---:|---:|
| String | 4.33 | 8.90 | 5.74 | 185.16 |
| Substring | 3.93 | 8.65 | 5.33 | 306.72 |
| [Character] | 0.60 | 0.69 | 2.65 | 0.014 |
| String.UTF8View | 1.04 | 6.85 | 2.39 | 0.008 |
| [UInt8] | 0.15 | 0.28 | 1.70 | 0.008 |

- `adjacentPairs()` と `windows(ofCount: 32)` は先頭が末尾より小さい組の個数、`chunked(by: ==)` は連続区間の個数を数えた。入力の i 番目は ASCII 値 `97 + ((i * 17 ^ (i >> 3)) % 26)` とした。
- `partitioningIndex` だけは a と z を各10万文字並べ、b〜y のいずれか以上になる先頭を探した。毎回同じ境界に到達する。文字列での添字移動を比較するための入力で、ランダムな検索時間とは異なる。
- 表現の変換は表の計測外。この String からの `Array(s)` は 1.43 ms、`Array(s.utf8)` は 0.0042 ms。短時間の測定値は桁の目安とする。

ASCII と分かっていてバイト単位で処理できるなら、まず `s.utf8` を試せる。窓を繰り返し走査するなら `[UInt8]` も候補になる。文字単位の位置が必要なら `[Character]` への変換を検討する。ASCII 以外では文字数とバイト数が異なるため、同じ問題を解いているかを先に確かめる。
