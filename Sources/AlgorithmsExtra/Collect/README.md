# Collect と traverse

Collect は Haskell の [`traverse`](https://hackage.haskell.org/package/base-4.21.0.0/docs/Data-Traversable.html#v:traverse) を下表の Applicative に特殊化したものである。

| Haskell | 変換しながら集める | 結果 |
|---|---|---|
| `Identity` | [`collect(f)`](Collect.swift)（標準の `map(f)` の別名） | 各入力を一つの値に変換し、入力順に並べる |
| `Maybe` | [`maybeCollect(f)`](MaybeCollect.swift) | 全要素の値を配列にまとめる。一つでも `nil` なら全体が `nil` |
| `Either e` | [`resultCollect(f)`](ResultCollect.swift) | 全要素の成功値を配列にまとめる。失敗したら最初のエラーを返す |
| リスト `[]` | [`flatCollect(f)`](FlatCollect.swift) | 各位置の候補から一つずつ選んだ列をすべて返す |

変換済みの入力には恒等変換 `{ $0 }` を渡す。たとえば `maybeCollect { $0 }` は、要素ごとに値があるかどうかを表す `[Int?]` を、配列全体が得られたかどうかを表す `[Int]?` に変換する。

```swift
let words = ["12", "x", "34"]
let numbers = words.map { Int($0) }       // [12, nil, 34]
numbers.maybeCollect { $0 }               // nil
words.maybeCollect { Int($0) }            // nil
words.compactMap { Int($0) }              // [12, 34]
```

## 変換と集約の関係

有限の入力と候補列に対し、変換 `f` が純粋で例外を投げなければ、`traverse f = sequenceA . map f` が成り立つ。

```swift
let xs = [1, 2]
let f = { (x: Int) in [x, -x] }
xs.flatCollect(f)             // [[1, 2], [1, -2], [-1, 2], [-1, -2]]
Array(xs.map(f).flatCollect()) // 同じ順序で同じ結果
```

引数なしの [`flatCollect()`](FlatCollect.swift) は、リストの Applicative に特殊化した `sequenceA` に対応する。各列から一つずつ選ぶ直積を一組ずつ返す。上の例では `Array` で全組を取り出している。

各位置の候補は、その位置の入力だけで決まる。前の位置でどの候補を選んだかを知る必要がないため、Applicative で表せる。

この等式が表すのは結果の一致である。Swift の即時評価の `map` は全要素を変換するが、`maybeCollect(f)` と `resultCollect(f)` は最初の失敗で入力の読み取りを止める。

[Collect のテスト](../../../Tests/AlgorithmsExtraTests/Collect/CollectLawsTests.swift) では、候補の順序や重複、結果が一致しても入力の消費量が異なる例を確認している。
