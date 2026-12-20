/// 単位コストのグラフで、同じ距離の全頂点から次の層への寄与をまとめて送る。
/// 同じ宛先への寄与は combine で統合する。辞書の順によらず結合できること。
/// 値が 0 でも到達を表す。到達できない頂点には送らない。
public func breadthFirstLayers<Vertex: Hashable, Value>(
  from initial: [Vertex: Value],
  combining combine: @escaping (Value, Value) -> Value,
  expand: ([Vertex: Value], (Vertex, Value) -> Void) -> Void
) -> [Vertex: (distance: Int, value: Value)] {
  var result: [Vertex: (distance: Int, value: Value)] = [:]
  var current = initial
  var distance = 0
  while !current.isEmpty {
    for (v, value) in current { result[v] = (distance, value) }
    var next: [Vertex: Value] = [:]
    expand(current) { v, value in
      guard result[v] == nil else { return }
      if let old = next[v] {
        next[v] = combine(old, value)
      } else {
        next[v] = value
      }
    }
    current = next
    distance += 1
  }
  return result
}
