# AtCoder 12問で見る列挙と復元

列挙した結果のうち、実際に必要なのはどの部分か。順位だけで選べる場合、添字だけを動かせる場合、答えの続きを後からたどれる場合を比較する。各節のリンク先に Swift の実装と照合用のテストがある。添字と配列内の位置は 0 始まりとする。

## 順位を選択肢の番号に変える

| 問題 | 求めるもの | 計算のしかた |
| --- | --- | --- |
| [ARC047 C](https://atcoder.jp/contests/arc047/tasks/arc047_c) | 辞書順で N! / K 番目の順列 | 幅 N, N−1, …, 1 の直積で 1/K の位置を求め、未使用の値から順に選ぶ |
| [ARC084 E](https://atcoder.jp/contests/arc084/tasks/arc084_c) | 長さ 1〜N の列を合わせた中央値 | 幅 K の直積で 1/2 の位置を求め、短い接頭辞を含めた順位に補正する |
| [ARC033 C](https://atcoder.jp/contests/arc033/tasks/arc033_3) | 小さい方から k 番目を削除 | 残った値のうち位置 k−1 の値を取り除く |
| [ABC234 D](https://atcoder.jp/contests/abc234/tasks/abc234_d) | 先頭から読んだ範囲で k 番目に大きな値 | 読んだ個数を m として、小さい方から位置 m−k の値を読む |
| [ARC160 A](https://atcoder.jp/contests/arc160/tasks/arc160_a) | 連続区間を反転した結果の K 番目 | 先頭が小さくなる候補を左端、大きくなる候補を右端から数え、中央なら次の位置に進む |

ARC047 C では二つの操作を組み合わせる。例えば N = 4、K = 2 なら、12 番目を選ぶための番号は順に `[1, 2, 1, 0]`。残っている値を小さい順に並べてその位置から抜くと、順列 `[2, 4, 3, 1]` が得られる。

前半は [直積の分位点](AlgorithmsAdvance+Quantiles.md) で求める。各段でどの候補を選んでも、続きの候補数が同じなら、総数を計算せずに選べる。後半は値の有無を 1 と 0 で表し、セグメント木の `max_right` で累積個数が指定位置を初めて超える値を探す。この後半だけを使うのが ARC033 C と ABC234 D だ。

[順位と削除のテスト](../Tests/ExperimentalTests/ContestReview/RelativeRanksTests.swift)・[分位点のテスト](../Tests/AlgorithmsAdvanceTests/Ranking/ProductQuantileTests.swift)

## 値の代わりに添字を動かす

| 問題 | 1 回の操作を添字で表す方法 |
| --- | --- |
| [ABC367 E](https://atcoder.jp/contests/abc367/tasks/abc367_e) | 出力位置ごとに読み出し元を記録する。同じ位置を何度読んでもよい |
| [ABC013 D](https://atcoder.jp/contests/abc013/tasks/abc013_4) | あみだくじの横棒を逆順に処理し、出発点から到着点への対応を作る |
| [AGC006 C](https://atcoder.jp/contests/agc006/tasks/agc006_c) | 隣り合う座標の差を並べると、期待値の更新が隣り合う差の交換になる |

出力の i 番目に入力の `p[i]` を置く操作を 2 回繰り返すと、読み出し元は `p[p[i]]` になる。反復回数のビットを上位から読み、対応を自分自身と合成し、ビットが 1 ならもう 1 回進める。

AGC006 C では中央の座標 b の期待値が a + c − b になる。更新後の左の差は c − b、右の差は b − a なので、交換だけで済む。`adjacentPairs()` で差を取り、交換をまとめて適用し、最後に `reductions` で座標に戻す。

[添字の合成と確率分岐の全列挙を比較するテスト](../Tests/ExperimentalTests/ContestReview/IndexCompositionTests.swift)

## 辞書順で最初の解を復元する

| 問題 | 保存する情報 |
| --- | --- |
| [ARC032 C](https://atcoder.jp/contests/arc032/tasks/arc032_3) | 仕事の最大件数、最初の仕事番号、次に参照する状態 |
| [ARC081 E](https://atcoder.jp/contests/arc081/tasks/arc081_c) | 部分列に現れない最短の文字列の長さ、先頭の文字、残りを求める状態 |
| [ABC417 E](https://atcoder.jp/contests/abc417/tasks/abc417_e) | 深さ優先探索で各頂点に初めて入ったときの親 |

上の 2 問では `selections` で解いた状態を参照し、最後に `sequence(first:next:)` で続きをたどる。同点の候補を先頭だけで比較できるのは、同じ先頭を選ぶと続きも一意に決まるからだ。ARC081 E では文字ごとに最初の出現位置を使う。そこで一致させると、残りの文字を探せる範囲が最も広くなる。

ABC417 E では隣接頂点を小さい順にたどる。例えば三角形で 0 から 2 に向かうとき、0 の隣接頂点をまとめて訪問済みにすると、1 から 2 に進めず、辞書順で先の経路 0 → 1 → 2 を逃す。`flatExpand(preorder:_:)` に渡す候補を遅延評価し、実際に進むときに親を記録する。訪問状態を更新するので、この列は一度だけ走査する。

[全部分集合・全部分列・全単純パスと比較するテスト](../Tests/ExperimentalTests/ContestReview/LexicographicRecoveryTests.swift)

## 指定された出現位置から列を組み立てる

[AGC008 D](https://atcoder.jp/contests/agc008/tasks/agc008_d) では、値 i の i 回目の出現位置が指定される。ここでは問題に合わせて値を 1〜N とする。指定位置より前に i−1 個、後ろに N−i 個が必要になる。

指定位置の早い順に、前に置く列と後ろに置く列をそれぞれ `lazy.flatMap` で作る。空きマスを左から埋め、前の列を使い切ったら後ろの列に移る。後ろに置ける値を遅らせ、前に置く値を早めても、どちらの条件も壊れない。前の列は締切の早い順、後ろの列は置けるようになる順に使う。指定位置の反対側に置く必要が生じたら `maybeCollect` で失敗を返す。

[小さい入力の全配置と比較するテスト](../Tests/ExperimentalTests/ContestReview/OccurrencePlacementTests.swift)
