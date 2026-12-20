extension Sequence {
  /// 各要素から出力を一つ作り、最後の状態と出力列を返す。初期値は出力しない。
  func mapAccum<State, Output>(
    _ initial: State, _ step: (inout State, Element) throws -> Output
  ) rethrows -> (state: State, outputs: [Output]) {
    var state = initial
    let outputs = try map { try step(&state, $0) }
    return (state, outputs)
  }
}
