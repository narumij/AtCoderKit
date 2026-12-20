# AtCoder Algorithm Lectures 盆栽ノート

[講座一覧](https://info.atcoder.jp/entry/algorithm_lectures/index)から選んだ題材を、どの知識をどの部品で表すか、何と比べて確かめるかの順にまとめた。難度は選定時の講座一覧の目安。

| 分野 | 現在の置き場所 |
| --- | --- |
| [整数・変換・畳み込み](#整数変換畳み込み) | 素数篩は Sources に実装した。部分集合変換と畳み込みは Tests で試している。 |
| [区間クエリ](#区間クエリ) | 演算とデータ構造を分けて Sources に実装した。 |
| [グラフと木](#グラフと木) | 探索、最短路、マッチング、木の走査と符号化をテストする。 |
| [平面幾何](#平面幾何) | Tests で実装と検証を進めている。[座標系と既存 API の比較](Geometry/README.md)も参照。 |
| [線形漸化式](#線形漸化式) | 検証方法まで決めた段階。 |

ここでいう Sources は [AtCoderLectures ターゲット](../../Sources/AtCoderLectures/)、Tests はこのテストターゲットを指す。Sources の実装を使うには `import AtCoderLectures` が必要になる。

## 整数・変換・畳み込み

| 講座 | 難度 | 何を確かめるか | 実装とテスト |
| --- | ---: | --- | --- |
| [素数篩](https://info.atcoder.jp/entry/algorithm_lectures/prime_sieve) | 3 | 素数と最小素因数を試し割りで確認し、線形篩とも比較する。 | [PrimeSieve](../../Sources/AtCoderLectures/NumberTheory/PrimeSieve.swift)・[テスト](NumberTheory/PrimeSieveTests.swift) |
| [ゼータ・メビウス変換（部分集合関係）](https://info.atcoder.jp/entry/algorithm_lectures/subset_zeta_mobius) | 4 | 部分集合・上位集合の和を全列挙と比べ、逆変換で元に戻す。 | [変換](SetOperationsAndSetFunctions/SubsetZetaMobius.swift)・[テスト](SetOperationsAndSetFunctions/SubsetZetaMobiusTests.swift) |
| [凸数列の min-plus 畳み込み](https://info.atcoder.jp/entry/algorithm_lectures/min_plus_convolution) | 4 | 二つの凸数列の隣接差分をマージして累積し、全組の最小値と比べる。 | [畳み込み](Convexity/MinPlusConvolution.swift)・[テスト](Convexity/MinPlusConvolutionTests.swift) |

## 区間クエリ

### 更新のない列の区間積

| 講座 | 難度 | 演算の条件と検証例 | 実装とテスト |
| --- | ---: | --- | --- |
| [スパーステーブル](https://info.atcoder.jp/entry/algorithm_lectures/sparse_table) | 3 | 二つの区間が重なるので、同じ値を重ねても結果が変わらない演算を使う。区間最小値をスライスと比べる。 | [SparseTable](../../Sources/AtCoderLectures/DataStructures/SparseTable.swift)・[テスト](DataStructures/SparseTableTests.swift) |
| [Disjoint Sparse Table](https://info.atcoder.jp/entry/algorithm_lectures/disjoint_sparse_table) | 4 | 区間を重ねずに結合する。文字列連結で左右の順序を確かめる。 | [DisjointSparseTable](../../Sources/AtCoderLectures/DataStructures/DisjointSparseTable.swift)・[テスト](DataStructures/DisjointSparseTableTests.swift) |
| [Sqrt Tree](https://info.atcoder.jp/entry/algorithm_lectures/sqrt_tree) | 5 | ブロックに分けて結合する。アフィン変換の合成で順序を確かめる。 | [SqrtTree](../../Sources/AtCoderLectures/DataStructures/SqrtTree.swift)・[テスト](DataStructures/SqrtTreeTests.swift) |

三つとも [RangeQueryOperator](../../Sources/AtCoderLectures/DataStructures/RangeQueryOperator.swift) で演算を指定し、非空の半開区間を `table[l..<r]` で読む。結合則は共通だが、べき等性が必要なのは SparseTable だけ。例えば最小値は三つで使えるが、和は重複分を二度足すので SparseTable には使えない。

### 区間内の順位と過去の版

| 講座 | 難度 | 何を確かめるか | 実装とテスト |
| --- | ---: | --- | --- |
| [Wavelet Matrix（基礎）](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_basic) | 6 | 指定値未満の個数と小さい順で k 番目の値を、区間をソートした結果と比べる。 | [WaveletMatrix](../../Sources/AtCoderLectures/DataStructures/WaveletMatrix.swift)・[テスト](DataStructures/WaveletMatrixTests.swift) |
| [Wavelet Matrix（発展）](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_advanced) | 7 | 各値に XOR を適用した後の k 番目を、実際に XOR してソートした結果と比べる。 | [WaveletMatrix+XOR](../../Sources/AtCoderLectures/DataStructures/WaveletMatrix+XOR.swift)・[テスト](DataStructures/WaveletMatrix+XORTests.swift) |
| [永続セグメント木](https://info.atcoder.jp/entry/algorithm_lectures/persistent_segment_tree) | 7 | 同じ版から分岐して一点更新し、過去の版も配列と比べる。 | [PersistentSegTree](../../Sources/AtCoderLectures/DataStructures/PersistentSegTree.swift)・[テスト](DataStructures/PersistentSegTreeTests.swift) |

区間更新は [PersistentLazySegTree](../../Sources/AtCoderLectures/DataStructures/PersistentLazySegTree.swift) に分けた。[テスト](DataStructures/PersistentLazySegTreeTests.swift)では、遅延更新が残った区間のコピーと過去の版を確認する。

### 次に試す候補

| 講座 | 難度 | 試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [区間クエリのためのモノイド設計](https://info.atcoder.jp/entry/algorithm_lectures/range_query_monoid_design) | 6 | [AALC001 K](https://atcoder.jp/contests/aalc001/tasks/aalc001_k) の個数・総和・順位付き総和を既存の SegTree で管理する。 | 挿入・削除のたびに配列をソートして計算し直す。重複と空集合も試す。 |
| [Wavelet Matrix（発展）](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_advanced) | 7 | 値に重みを持たせ、添字と値の両方で範囲を絞って重みを合計する。 | 条件に合う要素を一つずつ足す。範囲の端に同じ値を並べる。 |

## グラフと木

[辺番号と入力順](GraphTheory/InputOrderTests.swift)では、標準入力から作るときに表現を変えても、橋や全域木の辺番号が元の入力順（0 始まり）に対応することを確かめる。隣接リストだけを渡して作る場合、元の入力行は復元できない。

[関数グラフ](GraphTheory/FunctionalGraphTests.swift)で一つの始点からの到達数を求めるなら `reachableCount(from:)` を使う。ABC357 E のように全始点の合計を求めるなら `graph.reachableCounts().reduce(0, +)` で済む。行き止まりの強連結成分から順に数えるので、各始点から同じ閉路をたどり直す必要がない。

[ABC 6問の幅優先探索](GraphTheory/ABCBreadthFirstTests.swift)では、親を使う道しるべ（168 D）、経路の復元（270 C）、距離の集計（292 E・309 D）、最短経路の数え上げ（021 C・211 D）を比較できる。最短経路を数えるときは、親を一つだけ記録すると合流前の別経路を拾えない。`bfs(from:onShortestEdge:)` で距離が 1 増える辺をすべて受け取り、解答側で経路数を加算する。

[2-SAT](GraphTheory/TwoSATTests.swift) は、手元のデータに合わせて解き方を選ぶ。

- **節がある場合**は、ACL の `TwoSAT.add_clause` に各節を直接渡す。含意グラフを自分で作る必要はない。
- **含意グラフがある場合**は、そのまま `stronglyConnectedComponentIDs()` を呼ぶ。変数とその否定が同じ成分にあれば充足不能。充足可能なら、各変数とその否定のうち成分番号が大きい方を真にする。

10万変数の4ケースでは、節から解くと ACL 版が約4〜6倍速かった（Apple M1、Release、各10回の中央値）。両方式とも節の配列から始め、グラフ構築、充足判定、充足可能な場合の解の復元までを測った。ACL 版にはリテラル番号を変数番号と真偽値に分ける時間も含む。構築済みの含意グラフから解く場合は、この比較の対象外。

[グラフ理論用語集](https://info.atcoder.jp/entry/algorithm_lectures/graph_terms)の用語から型を選び、手元のデータの表し方と組み合わせる。例えば `UndirectedGraph<AdjacencyList>.stdin(n, m)` なら、無向グラフ、隣接リスト、標準入力を別々に指定できる。

| 選ぶもの | 実装 | 呼び出し例 |
| --- | --- | --- |
| グラフの種類 | [GraphTypes](../../Sources/AtCoderLectures/GraphTheory/GraphTypes/) | [二部グラフや DAG として扱う](GraphTheory/TypeChecks/GraphTypes.swift) |
| データの表現 | [Representations](../../Sources/AtCoderLectures/GraphTheory/Representations/) | [同じ辺を異なる種類のグラフで読む](GraphTheory/TypeChecks/Representations.swift) |
| 操作に必要な条件 | [種類の性質](../../Sources/AtCoderLectures/GraphTheory/GraphTypeProtocols/)・[表現から得られる情報](../../Sources/AtCoderLectures/GraphTheory/RepresentationProtocols/) | [親をたどる場合と子を列挙する場合](GraphTheory/TypeChecks/GraphTypeProtocols.swift) |
| アルゴリズム | [GraphAlgorithms](../../Sources/AtCoderLectures/GraphTheory/GraphAlgorithms/) | [問題固有の型で使う](GraphTheory/TypeChecks/GraphAlgorithms.swift) |
| 標準入力 | [GraphInput](../../Sources/AtCoderLectures/GraphTheory/GraphInput/) | [距離・経路・全域木](GraphTheory/TypeChecks/GraphInput.swift) |

[用語ごとの例](GraphTheory/TypeChecks/GraphTerms.swift)と[典型問題の例](GraphTheory/TypeChecks/TypicalProblems.swift)からも探せる。入力の形を保って使う例は[重みなし](GraphTheory/TypeChecks/UnweightedInput.swift)と[重み付き](GraphTheory/TypeChecks/WeightedInput.swift)に分けた。

`stdin(n, m)` は頂点番号を 1 始まりで読み、内部では 0 始まりで扱う。入力が 0 始まりなら `stdin(n, m, indexBase: 0)` と指定する。

`TypeChecks` では呼び出し方を型検査する。実行例は[無向グラフ](GraphTheory/UndirectedGraphTests.swift)、[有向グラフ](GraphTheory/DirectedGraphTests.swift)、[探索](GraphTheory/SearchTests.swift)、[重み付きグラフ](GraphTheory/WeightedGraphTests.swift)、[木の走査](GraphTheory/TreeTraversalTests.swift)を参照。

### 実行できる試作

| 題材 | 難度 | 何を確かめるか | 実装とテスト |
| --- | ---: | --- | --- |
| [Prüfer code](https://info.atcoder.jp/entry/algorithm_lectures/prufer_code) | 6 | ラベル付き木と整数列を相互に変換する。頂点が二つのときは空列になる。 | [符号化と復号](Counting/PruferCode.swift)・[テスト](Counting/PruferCodeTests.swift) |
| 木の帰りがけの処理 | — | 子孫数と高さを同じ走査で計算する。子の順序と辺のラベルも確かめる。 | [PostorderEdgeTests](GraphTheory/PostorderEdgeTests.swift) |

鉄則本 B65 なら、木をたどる順序は共通にできる。「部下がいなければ 0、いれば直属の部下の最高階級に 1 を足す」という規則は解答側に残せる。帰りがけの試作では Prüfer code の復号を使い、小さな木のすべての根で検証する。

### 木を列に変換する候補

| 講座 | 難度 | 試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [オイラーツアーテクニック](https://info.atcoder.jp/entry/algorithm_lectures/euler_tour_technique) | 4 | 各頂点の部分木を訪問順の半開区間で表す。 | 区間内の頂点集合と、各頂点から子をたどって集めた集合を比較する。 |
| [重軽分解（HLD）](https://info.atcoder.jp/entry/algorithm_lectures/heavy_light_decomposition) | 4 | 二頂点間の経路を、向きを保った区間の列に分ける。 | 親をたどって復元した頂点列と比べる。始点と終点を交換して再確認する。 |
| [線形時間 LCA](https://info.atcoder.jp/entry/algorithm_lectures/linear_time_lca) | 6 | 深さの差が常に ±1 になる巡回列で、最近共通祖先を求める。 | 小さい木の全頂点対で、親をたどる方法と比較する。 |

## 平面幾何

| 講座 | 難度 | Tests で試していること | 実装 |
| --- | ---: | --- | --- |
| [平面ベクトルの内積と外積](https://info.atcoder.jp/entry/algorithm_lectures/dot_cross_product_2d) | 2 | 内積・外積と三点の向きを整数で求める。 | [SIMD2 の拡張](Geometry/SIMD2+IntegerGeometry.swift) |
| [直線・線分・円](https://info.atcoder.jp/entry/algorithm_lectures/line_segment_circle) | 3 | 線分が端点で接する場合と内部で交わる場合を区別する。直線と円の交点も求める。 | [線分](Geometry/SegmentIntersection.swift)・[直線](Geometry/Line2D.swift)・[円](Geometry/Circle2D.swift) |
| [多角形](https://info.atcoder.jp/entry/algorithm_lectures/polygon) | 4 | 頂点の並びと符号付き面積の関係を調べる。 | [面積](Geometry/Sequence+SignedArea.swift)・[単純多角形](Geometry/SimplePolygon.swift) |

[平面幾何の実装と比較](Geometry/README.md)に、Swift の使用例、座標系、外積、線分の交差、Apple の API・DirectX・Metal・衝突判定の書籍との違いをまとめた。

## 線形漸化式

| 講座 | 難度 | 試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [線形漸化的数列の第 K 項](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_kth_term) | 6 | 初期値と係数から、途中の全項を並べずに第 k 項を求める。 | 小さい k で漸化式を順に計算した結果と比較する。 |
| [線形漸化式の復元](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_reconstruction) | 7 | 素数を法として生成した数列の先頭から漸化式を復元する。 | 復元に使わなかった後続の項を予測し、元の数列と照合する。 |
