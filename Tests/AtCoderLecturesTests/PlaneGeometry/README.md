# 平面幾何

[講座別の実装一覧に戻る](../README.md#平面幾何)

このフォルダでは、整数座標で判定できることと、交点の座標など浮動小数点で求めることを分けて試している。

| 調べたいこと | 実装 | テスト |
| --- | --- | --- |
| 内積・外積・三点の向き | [SIMD2 の拡張](SIMD2+IntegerGeometry.swift) | [整数座標](IntegerGeometryTests.swift) |
| 整数での判定と偏角順 | [判定](IntegerPredicates.swift)・[偏角ソート](ArgumentSort.swift) | [判定のテスト](IntegerPredicateTests.swift) |
| 直線と円の交点 | [直線](Line2D.swift)・[円](Circle2D.swift) | [直線と円](LineAndCircleTests.swift) |
| 線分の交差と符号付き面積 | [交差](SegmentIntersection.swift)・[面積](Sequence+SignedArea.swift) | [線分と面積](SegmentAndPolygonTests.swift) |
| 単純多角形 | [SimplePolygon](SimplePolygon.swift) | [多角形](SimplePolygonTests.swift) |
| 凸包 | [Andrew の単調鎖法](ConvexHull.swift) | [凸包](ConvexHullTests.swift) |

偏角ソートと凸包は講座の範囲に加えて試した。どちらも外積の符号を使う。

## AtCoder Geometry の規定と特徴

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

### グラフィックス系との違い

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

### Swift での使用例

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

### 座標系と回転方向

[講座の §5.2](https://info.atcoder.jp/entry/algorithm_lectures/dot_cross_product_2d) に合わせ、[a.orientation(b, c)](SIMD2+IntegerGeometry.swift) は三点の向きを 3 値で返す。
たとえば A = (0, 0)、B = (1, 0)、C = (0, 1) なら、どちらの座標系でも戻り値は 1 になる。

| 座標系（x 軸は右向き） | y 軸 | 画面上で A → B → C と進む向き |
| --- | --- | --- |
| 講座・[OpenGL の既定のウィンドウ座標](https://registry.khronos.org/OpenGL/specs/gl/glspec46.core.pdf#page=478) | 上向き | 反時計回り |
| [UIKit の既定のビュー座標](https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_context/dq_context.html) | 下向き | 時計回り |

## 『ゲームプログラミングのためのリアルタイム衝突判定』との照合

[原著の目次](https://realtimecollisiondetection.net/books/rtcd/toc/)と日本語版のサンプル（`CollisionDetectionSample/Sources/Original/`）を参照した。行番号は手元のサンプルに対応する。

### 外積と三点の向き

講座と Swift の `u.cross(v)` は u.x × v.y − u.y × v.x を返す。書籍では関数ごとに符号の約束が異なる。以下はすべて同じ座標系での比較。

| 書籍の関数 | 講座・Swift との対応 |
| --- | --- |
| `TriArea2D`（第3章 31行）と `Signed2DTriArea`（第5章 515行） | どちらも (B − A) × (C − A) と等しい。A、B、C が反時計回りなら正。 |
| `Cross2D(u, v)`（第5章 1275行） | `v.cross(u)` と等しい。u = (1, 0)、v = (0, 1) なら書籍は −1、Swift は +1。 |
| `PointInTriangle` の反時計回り用の版（第5章 1283行） | `Cross2D(P − A, B − A)` と引数も逆にしている。Swift では `A.orientation(B, P) < 0` なら辺 AB の右側にある。三辺とも右側に出なければ境界を含めて内側とする。 |

`Cross2D` を同じ引数順で Swift の `cross` に置き換えると左右が逆転する。これは画面の y 軸の向きとは別の違い。
講座では A ≠ B を前提とする。Swift の `orientation` は A = B でも 0 を返すが、この場合は有向直線を定められない。

### Apple の外積 API との比較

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

### DirectX との比較

Microsoft の [XMVector2Cross の仕様](https://learn.microsoft.com/en-us/windows/win32/api/directxmath/nf-directxmath-xmvector2cross)によると、DirectXMath も講座と同じ順序で u.x × v.y − u.y × v.x を計算する。結果の格納先が異なる。

| 演算 | u = (1, 0)、v = (0, 1) のときの戻り値 |
| --- | --- |
| 講座用の整数版 `u.cross(v)` | 1 |
| Apple の `simd_cross(u, v)` | (0, 0, 1) |
| DirectXMath の `XMVector2Cross(u, v)` | (1, 1, 1, 1) |

[Direct3D の画面座標](https://learn.microsoft.com/en-us/windows/win32/direct3d9/viewports-and-clipping)では y 軸が下を向く。画面上で (0, 0) → (1, 0) → (0, 1) とたどると、外積は正でも時計回りに見える。
[Direct3D 11 の既定のラスタライザー設定](https://learn.microsoft.com/en-us/windows/win32/api/d3d11/ns-d3d11-d3d11_rasterizer_desc)では、この時計回りの三角形が表を向く。`FrontCounterClockwise` を有効にすると表裏の判定が逆になる。外積の計算式は変わらない。

### Metal との比較

[Metal Shading Language 仕様書](https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf)の Geometric Functions では、`cross` の引数は 3 成分のベクトル。Swift の `simd_cross` と違い、シェーダーでは 2 成分の u、v に z = 0 を補ってから外積を取る。

```metal
float2 u = float2(1, 0);
float2 v = float2(0, 1);
float area2 = cross(float3(u, 0), float3(v, 0)).z;
```

この例では外積が (0, 0, 1) になり、z 成分は講座の外積と同じ 1 になる。

Metal の正規化デバイス座標では y 軸が上向き、ビューポート座標では下向きになる。同じ三角形でも、変換後の座標から外積を計算し直すと符号が逆になる。
[表面の頂点順の既定値](https://developer.apple.com/documentation/metal/mtlrendercommandencoder/setfrontfacing%28%5F%3A%29)は Direct3D 11 と同じく画面上で時計回り。`setFrontFacing` で変更できる。

### 線分の交差

[講座 §4.2](https://info.atcoder.jp/entry/algorithm_lectures/line_segment_circle)は共通点の個数を求める。書籍の `Test2DSegmentSegment`（第5章 §5.1.9.1、524–551行）は両線分の内部で横切る場合に限り、AB 上の係数 t と交点 A + t(B − A) を返す。[`segmentsIntersect`](SegmentIntersection.swift)は共通点があるかだけを返す。

| AB と CD の関係 | 講座 | 書籍の戻り値 | `segmentsIntersect` |
| --- | ---: | ---: | --- |
| 両方の内部で横切る | 1 | 1 | true |
| 端点を共有する、または一方の端点が他方の内部にある（共通点は一点） | 1 | 0 | true |
| 同一直線上で正の長さの区間を共有する | 無限個 | 0 | true |
| 離れている | 0 | 0 | false |
| 一方が長さ 0 で、その点が他方に含まれる | 前提外 | 0 | true |

書籍は両側で符号付き面積の積が負になることを要求する。`segmentsIntersect` は符号の積が 0 の場合も許し、x、y 両軸への射影が重なることを確かめる。単に比較を `< 0` から `<= 0` に変えるだけでは、同一直線上で離れた線分まで交差と判定してしまう。

表は丸め誤差がない場合の結果。書籍は `float` で四つ目の面積を他の三つから求める。`segmentsIntersect` は整数で四つの向きを個別に求める。座標差、積、差し引きの結果が整数型に収まる必要がある。

### 面積の単位

[多角形の講座 §5.2](https://info.atcoder.jp/entry/algorithm_lectures/polygon)は反時計回りの頂点列から外積の和を 2 で割って面積を求める。[Swift の twiceSignedArea()](Sequence+SignedArea.swift) は整数のまま符号と 2 倍の値を残す。三角形では書籍の `Signed2DTriArea` と一致する。上の例の A、B、C なら面積は 1/2、戻り値は 1。頂点順を逆にすると −1 になる。
