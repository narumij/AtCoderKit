# CheatCoderKit

SwiftPM の依存先に `.product(name: "CheatCoderKit", package: "AtCoderKit")` を指定すると、AtCoderKit と CheatCoder の機能を一緒に使えます。

```swift
import CheatCoderKit

let g = WeightedGraph(vertexCount: 3, undirectedEdges: [(0, 1, 3), (1, 2, 2)])
let path = g.dijkstra(from: 0).path(to: 2)  // [0, 1, 2]
let weight = g.minimumSpanningTree()?.weight  // 5
```

[日本語名と英語名の一覧](../../Tests/CheatCoderTests/README.md)
