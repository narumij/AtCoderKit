# Changelog

このプロジェクトの主な変更点を記録します。

フォーマットは [Keep a Changelog](https://keepachangelog.com/ja/1.1.0/) に基づいています。

## [Unreleased]

### Changed

- `productReductions` を AlgorithmsExtra から AlgorithmsAdvance へ移動。利用するには `import AlgorithmsAdvance` が必要。
- 深さ優先の行きがけ順で状態を列挙する `flatReductions` を `preorder` に改名し、AlgorithmsAdvance へ移動。初期値を指定する遅延版を残した。全件を配列で受け取るには `Array(xs.lazy.preorder(initial, step))` を使う。

- AlgorithmsExtra の `flatReduce`、`flatReductions`、`flatTransduce`、`flatSelections`、`flatCollect` は結果を配列で返す。従来の遅延列挙を使う場合は [呼び出し前に .lazy を付ける](Documentation/AlgorithmsExtra.md#flat-系の即時評価と遅延評価)。

- `transduce`、`maybeTransduce`、`resultTransduce` のクロージャから `inout` を削除。状態を値で受け取り、次の状態と出力を組にして返すよう変更。

- AlgorithmsExtra で最初の nil で処理を打ち切る5つの API の接頭辞を `compact` から `maybe` に変更。

- AlgorithmsExtra の `maybeCollect`、`maybeSelections`、`maybeTransduce` でエラーを投げるクロージャに対応。
- `flatSelections` と `flatTransduce` が探索中に出力配列を再利用するように変更。

- AlgorithmsExtra の分岐列挙 `selections` を `flatSelections` に改名。旧名は各入力から値を一つ作る操作に変わるため、既存の呼び出しは[移行例](Documentation/AlgorithmsExtra.md#selections-と-flatselections)を参照。

### Added

- `flatReductions` と `lazy.flatReductions` で、完走した各経路の初期値を含む状態履歴を取得できる。

- AlgorithmsExtra に `selections`、`maybeSelections`、`resultSelections` と `maybeTransduce`、`flatTransduce`、`resultTransduce` を暫定追加。

- AtCoderKit 統合パッケージを作成
  - `AcFoundation`、`AcCollections`、`AtCoder`、`BigNum`、`Collections`、`Algorithms`、`Numerics` を `@_exported import` で一括公開
- `static_modint` / `dynamic_modint` を `IOReader` で標準入力から読み込めるように対応
- `Power` ターゲットを追加
  - べき乗演算子 `**`（`FixedWidthInteger` と `Double` 向け）
- `Multiply` ターゲットを追加
  - `Array * Int` やタプル指定による多次元配列の生成
  - `String * Int` による文字列の繰り返し
- `BigIntExtra` ターゲットを追加
  - attaswift/BigInt の `BigInt` を `IOReader` で読み込めるように対応
  - `BigInt ** Int` のべき乗演算子（swift-ac-foundation から移動）
- `BigNumExtra` ターゲットを追加
  - swift-bignum の `BigInt` を `IOReader` で読み込めるように対応
- suffix array の二分探索テストを追加
