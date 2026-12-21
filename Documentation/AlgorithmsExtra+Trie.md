# Trie と Algorithms — 接頭辞をたどる、枝をたどる

`import AtCoderAdditionals` で `Trie`、`BinaryTrie`、`TriePaths` を使える。行きがけ順の列挙に `flatExpand(preorder:_:)` を使う例では、別途 `AlgorithmsExtra` を読み込む。

`abc` と `abd` を Trie に入れると、先頭の `a` と `ab` は同じ経路を通る。各ノードに番号を振ると、接頭辞の比較や集計にその番号を使える。

```text
0 ── a ── 1 ── b ── 2 ── c ── 3
                     └── d ── 4
```

| 欲しいもの | 操作 | 上の例 |
|---|---|---|
| 一つの語の終点 | Swift 標準の `reduce` | `abd` → 4 |
| 一つの語が通る全ノード | Swift Algorithms の [reductions](SwiftAlgorithms+reductions.md) | `abd` → 0, 1, 2, 4 |
| 根から分岐する全ノード | AlgorithmsExtra の [flatExpand(preorder:_:)](AlgorithmsExtra+DFS.md) | 子を文字順にたどると 0, 1, 2, 3, 4 |

`reductions` では入力の次の文字が進む枝を決める。`flatExpand(preorder:_:)` では今いるノードから進める枝をすべて返す。どちらも根を最初に受け取れる。

## 何を Trie に持たせるか

手元の ABC の調査記録で Trie を使う 5 問を比べた。

| 問題 | たどり方 | 問題ごとに記録するもの |
|---|---|---|
| [ABC353 E](https://atcoder.jp/contests/abc353/tasks/abc353_e) | 新しい語の接頭辞を順にたどる | その接頭辞を持つ既出語の数 |
| [ABC377 G](https://atcoder.jp/contests/abc377/tasks/abc377_g) | 同じ経路を深さとともにたどる | その接頭辞を持つ既出語の最短長 |
| [ABC403 E](https://atcoder.jp/contests/abc403/tasks/abc403_e) | 禁止された接頭辞を通るか調べる | 禁止の印と、まだ有効な語の通過数 |
| [ABC437 E](https://atcoder.jp/contests/abc437/tasks/abc437_e) | 親の末尾に整数を一つ足し、構築後に辞書順でたどる | そのノードで終わる列の番号 |
| [ABC475 E](https://atcoder.jp/contests/abc475/tasks/abc475_e) | 更新前後の正誤列をたどり、順位を調べる | 各部分木に属する列の件数 |

5 問に共通するのは、**同じ親から同じ要素で進むと、同じノードに着く**こと。文字列のほか、整数列や正誤列にも使える。以下ではこの操作を `Trie` に任せ、件数や最短長はノード番号を使って外から管理する。

## 一要素だけ進む

各例は冒頭の import と組み合わせて読む。

```swift
import Algorithms
import AlgorithmsExtra
import AtCoderAdditionals
```

根の番号は 0。辺がなければ子を作るので、`_advance` は登録用に使う。検索だけなら `_children[parent][key]` を読み、辺がなければそこで止める。

```swift
var words = Trie<UInt8>()
let end = "abc".utf8.reduce(0) { words._advance(from: $0, by: $1) }
let path = "abd".utf8.reductions(0) { words._advance(from: $0, by: $1) }

print(end)   // 3
print(path)  // [0, 1, 2, 4]
```

ここでは英小文字を 1 バイトずつ扱う。文字単位でたどるなら `Trie<Character>` にして、文字列を直接渡す。

### 終点だけ使うか、途中の接頭辞も使うか

| 辺がないとき | 終点だけ返す | 根からの経路を返す |
| --- | --- | --- |
| 子を作って進む | `reduce` → `_ensureNode` | `reductions` → `insertPath` |
| そこで止まり nil を返す | `maybeReduce` → `node` | `maybeReductions` → `path` |

どちらの列でも、一歩進む処理は同じで、辺の追加には `_advance`、検索には添字を使う。
`Trie` と `BinaryTrie` では、経路を作る操作と語の終端を登録する操作を分けている。`insert` は経路を作り、終端のノード番号を `_terminals` に登録して返す。`insertPath` は経路だけを作る。重複を数える場合は別に件数を記録する。

```swift
var trie = Trie<Character>()
trie.insert("abc")
trie.count            // 1
trie.contains("abc")  // true
trie.contains("ab")   // false
trie.remove("abc")    // true（経路は残る）
trie.isEmpty          // true
```

[Trie のテスト](../Tests/AtCoderAdditionalsTests/Trie/TrieTests.swift)と [BinaryTrie のテスト](../Tests/AtCoderAdditionalsTests/Trie/BinaryTrieTests.swift)で、空の列や途中で辺が欠ける場合の挙動を確かめている。

### 接頭辞で検索する

`longestPrefix(of:)` は入力の先頭に一致する最長の登録語を返す。`matches(withPrefix:)` は指定した接頭辞で始まる登録語をすべて返す。どちらも完全一致を含む。

```swift
var trie = Trie<Character>()
for word in ["a", "abc", "abd"] { trie.insert(word) }

trie.longestPrefix(of: "abx").map { String($0) }  // "a"（"ab" は未登録）
trie.matches(withPrefix: "ab").map { String($0) }.sorted()  // ["abc", "abd"]
```

一致しないときは、前者は `nil`、後者は空の列を返す。`matches(withPrefix:)` の列挙順は `Trie` では未指定、`BinaryTrie` では辞書順になる。

`matches(withPrefix:)` は接頭辞を一度たどり、呼び出し時点の登録語を遅延列挙する。先頭の 1 件だけなら `trie.matches(withPrefix: "ab").prefix(1)` で探索を途中で止められる。全件を配列にするには `Array(trie.matches(withPrefix: "ab"))` を使う。必要なメモリは返す語の長さの合計に比例する。

### 問題を解くときに覚えること

Trie に任せるのは、接頭辞をノード番号に変えるところまで。たとえば「この接頭辞を持つ語は何個か」は、番号を使って件数を足す問題になる。

空の列なら終点は根の 0、経路は `[0]` になる。経路を保存する必要がなければ `_ensureNode` と `node` を使う。

```swift
var tree = Trie<Character>()
let end = tree._ensureNode("abc")
let route = tree.insertPath("abd")
print(tree.node("ab") == route[2])  // true
print(tree.node("abc") == end)      // true
print(tree.node("abe") == nil)      // true
```

## ABC353 E — 共通接頭辞の長さを足す

`abc` と `abd` の共通接頭辞の長さは 2。長さ 1 の `a` と長さ 2 の `ab` で 1 回ずつ数えればよい。空の接頭辞は長さに寄与しないので、根を `dropFirst()` で除く。

```swift
var trie = Trie<UInt8>()
var count: [Int: Int] = [:]
var answer = 0

for word in ["abc", "abd", "ab"] {
  let nodes = trie.insertPath(word.utf8)
  for v in nodes.dropFirst() {
    answer += count[v, default: 0]
    count[v, default: 0] += 1
  }
}
print(answer)  // 6
```

最後の `ab` を登録するとき、`a` と `ab` には既に 2 語ずつ通っているので 4 を足す。先に件数を増やすと自分自身も数えてしまう。

ABC377 G では同じ `nodes` を `nodes.enumerated().dropFirst()` でたどる。根が 0 番目なので、添字がそのまま接頭辞の長さになる。長さ d の接頭辞を残すと、長さ m の既出語から m − d 文字を削り、長さ n の新しい語へ n − d 文字を足す。そこで各ノードには m の最小値だけを記録すればよい。

### 最後に一度だけ答えるなら、ノード番号を逆にたどる

今の `Trie` は子を作るたびに `_children` の末尾へ追加する。必ず親の番号より子の番号が大きいので、番号を逆順にたどると、親を処理する時点で子の集計がすべて終わっている。DFS のスタックも、語ごとの経路配列もいらない。

```swift
var trie = Trie<UInt8>()
var endings: [Int: Int] = [:]
for word in ["abc", "abd", "ab"] {
  endings[trie._ensureNode(word.utf8), default: 0] += 1
}

let counts = trie.subtreeTotals(endings, identity: 0, combine: +)
let answer = counts.dropFirst().reduce(0) { $0 + $1 * ($1 - 1) / 2 }
print(answer)  // 6
```

`ab` で終わる 1 語に、子の `abc` と `abd` の各 1 語を足すと、`ab` を接頭辞に持つ語は 3 語になる。このうち 2 語を選ぶ方法は 3 通り。`a` でも 3 通りなので合計は 6 になる。

登録後の集計は各辺を一度ずつ見るので、ノード数を V とすると時間計算量は O(V)。兄弟の辞書順が必要な処理ではキーを別途並べる。

### 接頭辞ごとの集計とモノイド

同じ接頭辞を持つ語は、そこで終わる語と、次の文字ごとに分けた語に分かれる。重複する語も登録した回数だけ数える。この分け方で集計できるかは、各グループの集計結果だけから全体の結果を求められるかで決まる。

| 求めるもの | 1 語の値 | 空の場合（単位元） | まとめ方 |
| --- | --- | --- | --- |
| 語数 | 1 | 0 | `+` |
| 最短の語長 | 語長 | `Int.max` | `min` |

単位元があり、まとめるときの括弧の付け方を変えても結果が同じなら、モノイドとして扱える。さらに上の二つは交換もできるので、辞書から子をどの順で取り出してもよい。文字列の連結もモノイドだが、辞書順の結果が欲しければ子の順序を指定する必要がある。

### 経路に配るか、終点から集めるか

たとえば `abcd` の長さ 4 は、根、`a`、`ab`、`abc`、`abcd` の最短長の候補になる。登録時にこの 5 か所を更新しても、終点に 4 を置いて子から親へ集めても、各接頭辞に届く値は同じになる。どの語についても、終点の祖先がちょうどその語の接頭辞だからだ。

| 答えが必要な時点 | 登録時にすること | 集計する場所 |
| --- | --- | --- |
| 次の語を読む前 | `insertPath` で経路を得る | 経路上の各ノードで更新する |
| 全語の登録後 | 終点に値を記録する | 子から親へ一度だけ集める |

`subtreeTotals` に、終点ごとの値と表の単位元・演算を渡すと、同じ木から両方の集計を取り出せる。

```swift
var tree = Trie<Character>()
var frequencies: [Int: Int] = [:]
var lengths: [Int: Int] = [:]
for word in ["abcd", "ab", "ab", "b"] {
  let v = tree._ensureNode(word)
  frequencies[v, default: 0] += 1
  lengths[v] = word.count
}
let counts = tree.subtreeTotals(frequencies, identity: 0, combine: +)
let shortest = tree.subtreeTotals(lengths, identity: Int.max, combine: min)
let ab = tree.node("ab")!
print(counts[ab], shortest[ab])  // 3 2
```

ABC377 G で使えるのは各時点の既出語だけ。全語をまとめて集計すると未来の語が混ざる。テストでは 1 語追加するたびにその時点の木を再集計し、経路上で更新した最短長と全ノードで照合した。提出時は経路上の更新だけで済む。

## 禁止する接頭辞を追加する場合（ABC403 E）

有効な語が何個あるかは、根の通過数で分かる。語を追加するときは `insertPath` で得た経路に禁止済みのノードがなければ、経路全体に 1 を足す。

今度は `ab` を禁止するとする。すでに `a` または `ab` が禁止されていれば何もしない。そうでなければ、`ab` の通過数を根、`a`、`ab` から一度ずつ引き、`ab` に禁止の印を付ける。以後、子孫へ向かう経路は必ずこの印を通るので、子孫の件数を消しに行く必要がない。禁止を解除しないことが前提になる。

[実装と直接計算の比較](../Tests/AtCoderAdditionalsTests/Trie/TrieTests.swift)では、同じ語の複数回の追加や、子を禁止してから親を禁止する場合も確かめている。

## 辞書順の順位と接頭辞の範囲

終点ごとの件数があれば、`sortedPaths(endings:)` で [TriePaths](../Sources/AtCoderAdditionals/Trie/TriePaths.swift) を作れる。ある語そのものが占める順位と、その語で始まるすべての列が占める順位を区別できる。

```swift
var tree = Trie<Character>()
var ends: [Int: Int] = [:]
for word in ["ab", "a", "", "ab", "apple", "b"] {
  ends[tree._ensureNode(word), default: 0] += 1
}
let sorted = tree.sortedPaths(endings: ends)
// 0: "", 1: "a", 2: "ab", 3: "ab", 4: "apple", 5: "b"
print(sorted.rank("a")!)       // 1..<2
print(sorted.prefixRange("a"))         // 1..<5
print(sorted.bisectLeft("ab"))         // 2
print(sorted.bisectRight("ab"))        // 4
print(String(sorted.unrank(4)!))  // apple
```

各ノードでは、そこで終わる語を子孫より先に数える。枝を一つ飛ばすたびに、その部分木の総数だけ順位が進む。これが `subtreeTotals` の語数をそのまま使える理由になる。

検索対象は作成時点の列に固定される。ノード数 V、最大分岐数 D とすると、辞書の操作とキーの比較を定数時間として、`Trie` の構築後に順位検索用の枝を整列する時間は平均 O(V log(D + 2))。各ノードの子をキー順に並べると、子の部分木が占める順位範囲も同じ順に並ぶ。検索はキーで、復元は順位範囲の上端で二分探索する。長さ L の列の検索・復元時間は O((L + 1) log(D + 2))。接頭辞に一致する件数だけなら、枝を整列せずに `tree.node(prefix).map { counts[$0] } ?? 0` で求められる。

### 更新が続く場合（ABC475 E）

`BinaryTrie` では枝の順序が 0、1 に決まっている。順位表の構築は平均 O(V) 時間で済むが、回答を一つ変更するたびに全体を作り直す必要はない。古い列の経路から 1 を引き、新しい列の経路に 1 を足す。固定長の列なら、1 の枝へ進むたびに 0 の子の件数を足し、最後に終点の件数を足すと、同順位の最後までの人数が分かる。

[全 64 盤面のテスト](../Tests/AtCoderAdditionalsTests/Trie/BinaryTrieTests.swift)では、この経路だけの更新で求めた人数を、毎回作り直した `sorted.bisectRight(row)` と照合している。

## ABC437 E — 親の位置から作り、根から読む

各列は、前に作った列の末尾に整数を一つ足して作る。親の終点を覚えておけば、毎回先頭からたどる必要がない。

```swift
let input = [(0, 2), (0, 1), (2, 3), (0, 1)]
var arrays = Trie<Int>()
var node = [0]
var ids: [Int: [Int]] = [:]

for (parent, value) in input {
  let v = arrays._advance(from: node[parent], by: value)
  ids[v, default: []].append(node.count)
  node.append(v)
}

let order = (0...).lazy.flatExpand(preorder: 0) { v, _ in
  arrays._children[v].sorted { $0.key < $1.key }.map(\.value)
}
print(order.flatMap { ids[$0] ?? [] })  // [2, 4, 3, 1]
```

2 番と 4 番はどちらも `[1]` なので、同じノードに番号が二つ残る。`flatExpand(preorder:_:)` は親を子より先に返すため、`[1]` の両方を出してから `[1, 3]` を出せる。最後に根の次の枝へ移り、`[2]` を出す。子を並べるときにだけキーの大小を比較する。

## 計算量と使い分け

辞書の検索と更新を平均定数時間とすると、長さ L の語の登録には平均 O(L) 時間かかる。上の `reductions` は経路を配列にするため、一時的に O(L) の領域を使う。ABC353 E の最初の例に続けて通過回数をその場で足すなら、次のように直接書けば経路の配列を省ける。

```swift
var current = 0
for byte in "abe".utf8 {
  current = trie._advance(from: current, by: byte)
  answer += count[current, default: 0]
  count[current, default: 0] += 1
}
print(answer)  // 12
```

ABC437 E の例では、N 列から作るノードは根を含めて最大 N + 1 個。各ノードで子を並べ替える時間は合計で最悪 O(N log N) になる。子の順序を問わない問題では並べ替えを省ける。

## 子が二つに限られる場合

ABC475 E の正誤列は、各位置で 0 と 1 の二つにしか分岐しない。そこで、子を辞書で引く方法と、0 用と 1 用のノード番号を一つずつ持つ方法を比べた。

| 子の持ち方 | 構築と破棄の時間 |
|---|---:|
| ノードごとに `[Int: Int]` を持つ | 30.78 ms |
| ノードごとに `(Int, Int)` を持ち、未登録を −1 で表す | 3.23 ms |

16 ビットの全 65,536 列を昇順に挿入し、通過したノード番号の総和が一致することを確かめた。Swift 6.4.4、arm64 macOS、`-O` で各方式を一度実行した後、順番を入れ替えながら 5 回測った中央値。メモリ使用量や順位の計算時間は測っていない。

この入力ではすべての内部ノードに二つの子がある。ABC437 E のように任意の整数をキーにする場合や、英小文字の一部にしか枝がない場合に、同じ差が出るとは限らない。親とキーから子の番号を得る操作は共通でも、子の格納方法はキーの種類と実際の分岐数に応じて選べる。
