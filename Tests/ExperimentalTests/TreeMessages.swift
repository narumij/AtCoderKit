/// 無向木で各隣接点から届く値を隣接リスト順に返す。
/// send は送信元、宛先、宛先以外からの集約値を受け取る。merge は結合的で identity は両側単位元。
func treeMessages<Value>(
  _ graph: [[Int]], identity: Value,
  merging merge: (Value, Value) -> Value,
  send: (Int, Int, Value) -> Value
) -> [[Value]] {
  guard !graph.isEmpty else { return [] }
  var order = [0]
  var parent = Array(repeating: -1, count: graph.count)
  var i = 0
  while i < order.count {
    let v = order[i]
    for u in graph[v] where u != parent[v] {
      precondition(u != 0 && parent[u] == -1)
      parent[u] = v
      order.append(u)
    }
    i += 1
  }
  precondition(order.count == graph.count)

  var towardParent = Array(repeating: identity, count: graph.count)
  for v in order.dropFirst().reversed() {
    let rest = graph[v].reduce(identity) { $1 == parent[v] ? $0 : merge($0, towardParent[$1]) }
    towardParent[v] = send(v, parent[v], rest)
  }

  var fromParent = Array(repeating: identity, count: graph.count)
  var incoming = Array(repeating: [Value](), count: graph.count)
  for v in order {
    let values = graph[v].map { $0 == parent[v] ? fromParent[v] : towardParent[$0] }
    incoming[v] = values
    var prefix = [identity]
    for value in values { prefix.append(merge(prefix.last!, value)) }
    var suffix = identity
    for j in graph[v].indices.reversed() {
      let u = graph[v][j]
      if u != parent[v] { fromParent[u] = send(v, u, merge(prefix[j], suffix)) }
      suffix = merge(values[j], suffix)
    }
  }
  return incoming
}
