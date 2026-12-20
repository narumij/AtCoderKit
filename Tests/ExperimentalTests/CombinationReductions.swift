import AlgorithmsExtra

extension Collection {

  /// k 個の組合せを入力順に畳み込み、combinations と同じ順で一つずつ返す。
  /// 共通の先頭部分は一度だけ計算する。演算は以前の結果を変更しないこと。
  func combinationReductions<Result>(
    ofCount k: Int,
    _ initial: Result,
    _ combine: @escaping (Result, Element) -> Result
  ) -> some Sequence<Result> {
    precondition(k >= 0)
    #if true
    let n = k == 0 ? 0 : count
    let root = (next: startIndex, remaining: n, value: initial)
    return sequence(state: [root]) { stack -> Result? in
      while let node = stack.popLast() {
        let needed = k - stack.count
        if needed == 0 { return node.value }
        if node.remaining < needed { continue }

        let next = index(after: node.next)
        let remaining = node.remaining - 1
        // 戻ってきたらこの要素を飛ばす。先に、この要素を選んだ続きを調べる。
        stack.append((next, remaining, node.value))
        stack.append((next, remaining, combine(node.value, self[node.next])))
      }
      return nil
    }
    #else
    return (0..<k).flatReduce((next: startIndex, value: initial)) { state, depth in
      indices[state.next...].dropLast(k - depth - 1).lazy.map { i in
        (next: index(after: i), value: combine(state.value, self[i]))
      }
    }.lazy.map(\.value)
    #endif
  }
}
