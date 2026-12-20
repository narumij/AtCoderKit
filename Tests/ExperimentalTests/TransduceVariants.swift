import AlgorithmsExtra

extension Sequence {
  /// nil で打ち切り、状態と出力の両方を破棄する。
  func compactTransduce<State, Output>(
    _ initial: State, _ step: (inout State, Element) -> Output?
  ) -> (state: State, outputs: [Output])? {
    var state = initial
    guard let outputs = compactCollect({ step(&state, $0) }) else { return nil }
    return (state, outputs)
  }

  /// 最初のエラーを残し、それ以降の入力を消費しない。
  func resultTransduce<State, Output, Failure: Error>(
    _ initial: State, _ step: (inout State, Element) -> Result<Output, Failure>
  ) -> Result<(state: State, outputs: [Output]), Failure> {
    var state = initial
    return resultCollect { step(&state, $0) }.map { (state, $0) }
  }
}

extension Collection {
  /// 完走した枝ごとに最終状態と出力列を返す。空入力には空の出力列が一つある。
  /// 比較用。各段で配列を伸ばすため、深さ n の一本道でもコピーに O(n²) 時間がかかり得る。
  func flatTransduce<State, Output, Choices: Sequence>(
    _ initial: State, _ step: @escaping (State, Element) -> Choices
  ) -> some Sequence<(state: State, outputs: [Output])> where Choices.Element == (State, Output) {
    flatReduce((state: initial, outputs: [Output]())) { path, element in
      step(path.state, element).lazy.map { next, output in
        (state: next, outputs: path.outputs + [output])
      }
    }
  }
}
