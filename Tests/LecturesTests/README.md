# AtCoder Algorithm Lectures 盆栽候補

[講座一覧](https://info.atcoder.jp/entry/algorithm_lectures/index)から、小さく作って試せるもの、別の問題でも使い回せるものを選んだ。
難度は講座一覧の目安。右の二列は AtCoderKit での実験案で、実装するかどうかは未定。

## 小さく始められるもの

| 講座 | 難度 | 最初に試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [素数篩](https://info.atcoder.jp/entry/algorithm_lectures/prime_sieve) | 3 | 上限までの素数を列挙する。次に各数の最小素因数も記録する。 | 試し割りと比較する。上限を素数の平方の前後に置く。 |
| [ゼータ・メビウス変換（部分集合関係）](https://info.atcoder.jp/entry/algorithm_lectures/subset_zeta_mobius) | 4 | ビット集合ごとに全部分集合の値の和を求める。 | 小さい集合で全列挙と比較し、逆変換で元に戻るか調べる。 |
| [凸数列の min-plus 畳み込み](https://info.atcoder.jp/entry/algorithm_lectures/min_plus_convolution) | 4 | 凸数列を二つ用意し、隣接差分をマージして初項から累積する。 | 各添字の和について全組を調べた最小値と比較する。 |
| [Prüfer code](https://info.atcoder.jp/entry/algorithm_lectures/prufer_code) | 6 | ラベル付き木を整数列に符号化し、木に戻す。 | 小さな符号列を全列挙して往復させる。頂点数 2 の空列も含める。 |

## 区間クエリ

| 講座 | 難度 | 最初に試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [区間クエリのためのモノイド設計](https://info.atcoder.jp/entry/algorithm_lectures/range_query_monoid_design) | 6 | [AALC001 K](https://atcoder.jp/contests/aalc001/tasks/aalc001_k) の個数・総和・順位付き総和を既存の SegTree で管理する。 | 挿入・削除のたびに配列をソートして計算し直す。重複と空集合も試す。 |
| [スパーステーブル](https://info.atcoder.jp/entry/algorithm_lectures/sparse_table) | 3 | 更新のない配列の区間最小値を求める。 | 全非空区間でスライスの `min()` と比較する。 |
| [Disjoint Sparse Table](https://info.atcoder.jp/entry/algorithm_lectures/disjoint_sparse_table) | 4 | 区間を重ねずに結合する。文字列連結で順序も試す。 | スライスの `joined()` と比較する。長さ 1 の区間も含める。 |
| [Sqrt Tree](https://info.atcoder.jp/entry/algorithm_lectures/sqrt_tree) | 5 | 同じ静的区間積をブロック分割で求める。 | Disjoint Sparse Table と答えを照合し、保持する要素数を比べる。 |
| [Wavelet Matrix（基礎）](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_basic) | 6 | 区間内の指定値未満の個数と、昇順で k 番目の値を求める。 | 重複の多い配列で、区間を取り出してソートした結果と比べる。 |
| [Wavelet Matrix（発展）](https://info.atcoder.jp/entry/algorithm_lectures/wavelet_matrix_advanced) | 7 | 値に重みを持たせ、添字と値の両方で範囲を絞って重みを合計する。 | 条件に合う要素を一つずつ足す。範囲の端に同じ値を並べる。 |
| [永続セグメント木](https://info.atcoder.jp/entry/algorithm_lectures/persistent_segment_tree) | 7 | 過去の版を指定して一点更新し、新しい版を作る。 | 同じ版から二つに分岐させ、親と両方の子の区間和を配列と照合する。 |

## 木を列に変換する

| 講座 | 難度 | 最初に試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [オイラーツアーテクニック](https://info.atcoder.jp/entry/algorithm_lectures/euler_tour_technique) | 4 | 各頂点の部分木を訪問順の半開区間で表す。 | 区間内の頂点集合と、各頂点から子をたどって集めた集合を比較する。 |
| [重軽分解（HLD）](https://info.atcoder.jp/entry/algorithm_lectures/heavy_light_decomposition) | 4 | 二頂点間の経路を、向きを保った区間の列に分ける。 | 親をたどって復元した頂点列と比べる。始点と終点を交換して再確認する。 |
| [線形時間 LCA](https://info.atcoder.jp/entry/algorithm_lectures/linear_time_lca) | 6 | 深さの差が常に ±1 になる巡回列で、最近共通祖先を求める。 | 小さい木の全頂点対で、親をたどる方法と比較する。 |

## 平面幾何

| 講座 | 難度 | 最初に試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [平面ベクトルの内積と外積](https://info.atcoder.jp/entry/algorithm_lectures/dot_cross_product_2d) | 2 | 整数座標の三点の向きを外積の符号で判定する。 | 二点を交換すると符号が反転するか調べる。共線と同一点も試す。 |
| [直線・線分・円](https://info.atcoder.jp/entry/algorithm_lectures/line_segment_circle) | 3 | 端点を含めて二線分が交わるか判定する。 | 交差、端点での接触、共線上の重なり、離れた線分を区別する。 |
| [多角形](https://info.atcoder.jp/entry/algorithm_lectures/polygon) | 4 | 外積を足して多角形の符号付き面積の 2 倍を整数で求める。 | 頂点列の逆順で符号が反転し、巡回シフトでは値が変わらないか調べる。 |

### AtCoder Geometry の規定と特徴

`AtCoderGeometry` はここで検討しているライブラリの仮称。以下は講座から読み取れる慣習と今回の実装方針を整理したもので、AtCoder 公式の統一 API 仕様ではない。

| 項目 | 規定・特徴 |
| --- | --- |
| 座標系 | x 軸右向き、y 軸上向き |
| 回転方向 | 反時計回りを正とする |
| 点・ベクトル | 二次元の成分で表現 |
| 内積 | スカラー |
| 外積 | 符号付きスカラー x₁y₂ − y₁x₂ |
| 三点の向き | 左側 `+1`、右側 `-1`、共線 `0` |
| CCW | 必要に応じて共線を細分化した 5 分類も使う |
| 面積 | 整数座標では面積の 2 倍を整数で扱える |
| 線分 | 両端点を含む閉区間 |
| 線分の交差 | 講座では共通点を 0 個・1 個・無限個に分類する。`segmentsIntersect` は共通点の有無を返す |
| 多角形 | 反時計回りの頂点列を基本とする |
| 数値計算 | 整数で判定できるものは整数演算を活用する |

#### グラフィックス系との違い

競技プログラミングで特に重視するのは次の三つ。

- 外積を二次元の演算として完結させる。
- 交点の座標を求めずに、位置関係だけで問題を解決する。
- 除算や平方根を避け、整数演算で厳密に判定する。

外積の符号そのものは Apple SIMD、Metal、DirectXMath とも一致する。

普段使っている座標系や API によって、戸惑いやすい点が異なる。親和性は各分野の慣習から見た目安で、◎ はそのまま使いやすい場合、○ は座標や型の対応を確認したい場合、△ は符号や境界条件の解釈に特に注意したい場合を示す。

| 普段使う分野・API | 戸惑いやすい点 | 親和性 |
| --- | --- | :---: |
| 数学・計算幾何 | 特になし | ◎ |
| 競技プログラミング | 特になし | ◎ |
| OpenGL | 二次元の外積をスカラーで返す | ◎ |
| Apple SIMD | 外積の z 成分に相当する値を直接返す | ◎ |
| SceneKit | 三次元の点をどの平面に投影するかを決める必要がある | ○ |
| DirectX | 画面座標では y 軸が下向きになり、回転方向の見え方が変わる | ○ |
| Metal | 正規化デバイス座標からビューポート座標に移ると外積の符号が反転する | ○ |
| UIKit・SwiftUI | 既定のビュー座標では y 軸が下向きで、左右や回転方向の解釈が逆になる | △ |
| 『ゲームプログラミングのためのリアルタイム衝突判定』の読者 | 書籍の `Cross2D` とは符号が逆で、線分の端点接触や重なりの扱いも異なる | △ |

#### Swift での使用例

既存の `SIMD2` を土台に、競技プログラミングで必要な数学的操作を提供する。中間計算も含めて整数型の範囲に収まることを前提とする。

```swift
let a = SIMD2<Int64>(1, 2)
let b = SIMD2<Int64>(3, 4)
let c = SIMD2<Int64>(1, 5)

a.dot(b)             // 11
a.cross(b)           // -2
a.lengthSquared      // 5
a.orientation(b, c)  // 1
```

#### 座標系と回転方向

[講座の §5.2](https://info.atcoder.jp/entry/algorithm_lectures/dot_cross_product_2d) に合わせ、[a.orientation(b, c)](PlaneGeometry/SIMD2+IntegerGeometry.swift) は三点の向きを 3 値で返す。
たとえば A = (0, 0)、B = (1, 0)、C = (0, 1) なら、どちらの座標系でも戻り値は 1 になる。

| 座標系（x 軸は右向き） | y 軸 | 画面上で A → B → C と進む向き |
| --- | --- | --- |
| 講座・[OpenGL の既定のウィンドウ座標](https://registry.khronos.org/OpenGL/specs/gl/glspec46.core.pdf#page=478) | 上向き | 反時計回り |
| [UIKit の既定のビュー座標](https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_context/dq_context.html) | 下向き | 時計回り |

### 『ゲームプログラミングのためのリアルタイム衝突判定』との照合

[原著の目次](https://realtimecollisiondetection.net/books/rtcd/toc/)と日本語版のサンプル（`CollisionDetectionSample/Sources/Original/`）を参照した。行番号は手元のサンプルに対応する。

#### 外積と三点の向き

講座と Swift の `u.cross(v)` は u.x × v.y − u.y × v.x を返す。書籍では関数ごとに符号の約束が異なる。以下はすべて同じ座標系での比較。

| 書籍の関数 | 講座・Swift との対応 |
| --- | --- |
| `TriArea2D`（第3章 31行）と `Signed2DTriArea`（第5章 515行） | どちらも (B − A) × (C − A) と等しい。A、B、C が反時計回りなら正。 |
| `Cross2D(u, v)`（第5章 1275行） | `v.cross(u)` と等しい。u = (1, 0)、v = (0, 1) なら書籍は −1、Swift は +1。 |
| `PointInTriangle` の反時計回り用の版（第5章 1283行） | `Cross2D(P − A, B − A)` と引数も逆にしている。Swift では `A.orientation(B, P) < 0` なら辺 AB の右側にある。三辺とも右側に出なければ境界を含めて内側とする。 |

`Cross2D` を同じ引数順で Swift の `cross` に置き換えると左右が逆転する。これは画面の y 軸の向きとは別の違い。
講座では A ≠ B を前提とする。Swift の `orientation` は A = B でも 0 を返すが、この場合は有向直線を定められない。

#### Apple の外積 API との比較

macOS、Swift 6.4.2 で、同じ成分を同じ順序で渡した。3 次元の入力では z を 0 とした。画面への座標変換は行っていない。

| 入力 | 計算方法 | 講座の外積に対応する値 |
| --- | --- | --- |
| `SIMD2<Double>` | [`simd_cross`](https://developer.apple.com/documentation/simd/simd_cross-3ukic) | 戻り値の z 成分 |
| `CGPoint`、`CGVector` | 原点から各点へのベクトルを作り、dx、dy を `SIMD2<Double>` に移して `cross` | 戻り値の z 成分 |
| [SCNVector3](https://developer.apple.com/documentation/scenekit/scnvector3) | `SIMD3<Float>` に変換して `simd_cross` | 戻り値の z 成分 |
| `GLKVector3` | `GLKVector3CrossProduct` | 戻り値の z 成分 |
| `Spatial.Vector3D` | [`cross`](https://developer.apple.com/documentation/spatial/vector3d/cross%28%5F%3A%29) | 戻り値の z 成分 |

5 通りとも (1, 0) × (0, 1) は 1、逆順なら −1、(1, 2) × (3, 4) は −2、(1, 2) × (2, 4) は 0 だった。
`CGPoint`、`CGVector`、`SCNVector3` には、この環境で直接呼べる `cross` がなかった。変換後の結果と各型が提供する演算を区別する。
講座用の整数版は外積の値をスカラーで返す。`orientation` はその符号だけを返す。

#### DirectX との比較

Microsoft の [XMVector2Cross の仕様](https://learn.microsoft.com/en-us/windows/win32/api/directxmath/nf-directxmath-xmvector2cross)によると、DirectXMath も講座と同じ順序で u.x × v.y − u.y × v.x を計算する。結果の格納先が異なる。

| 演算 | u = (1, 0)、v = (0, 1) のときの戻り値 |
| --- | --- |
| 講座用の整数版 `u.cross(v)` | 1 |
| Apple の `simd_cross(u, v)` | (0, 0, 1) |
| DirectXMath の `XMVector2Cross(u, v)` | (1, 1, 1, 1) |

[Direct3D の画面座標](https://learn.microsoft.com/en-us/windows/win32/direct3d9/viewports-and-clipping)では y 軸が下を向く。画面上で (0, 0) → (1, 0) → (0, 1) とたどると、外積は正でも時計回りに見える。
[Direct3D 11 の既定のラスタライザー設定](https://learn.microsoft.com/en-us/windows/win32/api/d3d11/ns-d3d11-d3d11_rasterizer_desc)では、この時計回りの三角形が表を向く。`FrontCounterClockwise` を有効にすると表裏の判定が逆になる。外積の計算式は変わらない。

#### Metal との比較

[Metal Shading Language 仕様書](https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf)の Geometric Functions では、`cross` の引数は 3 成分のベクトル。Swift の `simd_cross` と違い、シェーダーでは 2 成分の u、v に z = 0 を補ってから外積を取る。

```metal
float2 u = float2(1, 0);
float2 v = float2(0, 1);
float area2 = cross(float3(u, 0), float3(v, 0)).z;
```

この例では外積が (0, 0, 1) になり、z 成分は講座の外積と同じ 1 になる。

Metal の正規化デバイス座標では y 軸が上向き、ビューポート座標では下向きになる。同じ三角形でも、変換後の座標から外積を計算し直すと符号が逆になる。
[表面の頂点順の既定値](https://developer.apple.com/documentation/metal/mtlrendercommandencoder/setfrontfacing%28%5F%3A%29)は Direct3D 11 と同じく画面上で時計回り。`setFrontFacing` で変更できる。

#### 線分の交差

[講座 §4.2](https://info.atcoder.jp/entry/algorithm_lectures/line_segment_circle)は共通点の個数を求める。書籍の `Test2DSegmentSegment`（第5章 §5.1.9.1、524–551行）は両線分の内部で横切る場合に限り、AB 上の係数 t と交点 A + t(B − A) を返す。[`segmentsIntersect`](PlaneGeometry/SegmentIntersection.swift)は共通点があるかだけを返す。

| AB と CD の関係 | 講座 | 書籍の戻り値 | `segmentsIntersect` |
| --- | ---: | ---: | --- |
| 両方の内部で横切る | 1 | 1 | true |
| 端点を共有する、または一方の端点が他方の内部にある（共通点は一点） | 1 | 0 | true |
| 同一直線上で正の長さの区間を共有する | 無限個 | 0 | true |
| 離れている | 0 | 0 | false |
| 一方が長さ 0 で、その点が他方に含まれる | 前提外 | 0 | true |

書籍は両側で符号付き面積の積が負になることを要求する。`segmentsIntersect` は符号の積が 0 の場合も許し、x、y 両軸への射影が重なることを確かめる。単に比較を `< 0` から `<= 0` に変えるだけでは、同一直線上で離れた線分まで交差と判定してしまう。

表は丸め誤差がない場合の結果。書籍は `float` で四つ目の面積を他の三つから求める。`segmentsIntersect` は整数で四つの向きを個別に求める。座標差、積、差し引きの結果が整数型に収まる必要がある。

#### 面積の単位

[多角形の講座 §5.2](https://info.atcoder.jp/entry/algorithm_lectures/polygon)は反時計回りの頂点列から外積の和を 2 で割って面積を求める。[Swift の twiceSignedArea()](PlaneGeometry/Sequence+SignedArea.swift) は整数のまま符号と 2 倍の値を残す。三角形では書籍の `Signed2DTriArea` と一致する。上の例の A、B、C なら面積は 1/2、戻り値は 1。頂点順を逆にすると −1 になる。

## 線形漸化式

| 講座 | 難度 | 最初に試すこと | 確かめ方 |
| --- | ---: | --- | --- |
| [線形漸化的数列の第 K 項](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_kth_term) | 6 | 初期値と係数から、途中の全項を並べずに第 k 項を求める。 | 小さい k で漸化式を順に計算した結果と比較する。 |
| [線形漸化式の復元](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_reconstruction) | 7 | 素数を法として生成した数列の先頭から漸化式を復元する。 | 復元に使わなかった後続の項を予測し、元の数列と照合する。 |
