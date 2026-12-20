# CheatCoderKit

SwiftPM の依存先に `.product(name: "CheatCoderKit", package: "AtCoderKit")` を指定すると、AtCoderKit と CheatCoder の機能を一緒に使えます。

```swift
import CheatCoderKit

let g = WeightedGraph(vertexCount: 3, undirectedEdges: [(0, 1, 3), (1, 2, 2)])
let path = g.dijkstra(from: 0).path(to: 2)  // [0, 1, 2]
let weight = g.minimumSpanningTree()?.weight  // 5
```

[日本語名と英語名の一覧](../../Tests/CheatCoderTests/README.md)

グラフ、素数篩、盤面、探索も同じ import で使えます。

```swift
let grid = Grid(cells: [Array("S#"), Array(".G")])
let graph = GridGraph(grid.layer("#").inverted())
let distance = graph.distance(from: [0, 0], to: [1, 1])  // 2
```

必要な機能だけを使う場合は、SwiftPM で AtCoderLectures、SwiftGrid、AlgorithmsExtra、AlgorithmsAdvance、AtCoderAdditionals、CheatCoder を個別に選べます。従来の AtCoderKit の再エクスポートは変わりません。
