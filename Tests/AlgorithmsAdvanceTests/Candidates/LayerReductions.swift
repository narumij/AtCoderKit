extension Sequence {
  // 初期値を含め、要求された段までだけ進む。空の段でも入力位置を一つ進める。
  func layerReductions<Layer>(
    _ initial: Layer, _ advance: @escaping (Layer, Element) -> Layer
  ) -> some Sequence<Layer> {
    sequence(state: (input: makeIterator(), layer: initial, first: true)) { cursor in
      if cursor.first {
        cursor.first = false
      } else {
        guard let element = cursor.input.next() else { return nil }
        cursor.layer = advance(cursor.layer, element)
      }
      return .some(cursor.layer)
    }
  }

  // 親の順に子を並べる。値が等しくても別の経路として残す。
  func flatReduceLayers<State, Children: Sequence>(
    _ initial: State, _ step: @escaping (State, Element) -> Children
  ) -> some Sequence<[State]> where Children.Element == State {
    layerReductions([initial]) { states, x in
      states.flatMap { step($0, x) }
    }
  }

  // 新しい要素を選ぶ組を後半にまとめると、添字がそのままビットマスクになる。
  func subsetReductions<State>(
    _ initial: State, _ combine: @escaping (State, Element) -> State
  ) -> some Sequence<[State]> {
    layerReductions([initial]) { states, x in
      states + states.map { combine($0, x) }
    }
  }

  func countedLayers<State: Hashable, Count: AdditiveArithmetic, Children: Sequence>(
    _ initial: State, unit: Count, _ step: @escaping (State, Element) -> Children
  ) -> some Sequence<[State: Count]> where Children.Element == State {
    layerReductions([initial: unit]) { counts, x in
      var next: [State: Count] = [:]
      for (state, count) in counts {
        for child in step(state, x) {
          next[child, default: .zero] += count
        }
      }
      return next
    }
  }
}
