import Algorithms

public extension Collection {
  /// 選ぶ個数を範囲で指定する。0... は空集合を含み、1... は除く。同じ値も位置で区別する。
  ///
  ///     Array([2, 1].組合せ(ofCount: 1...))  // [[2], [1], [2, 1]]
  @available(*, deprecated, renamed: "combinations(ofCount:)")
  func 組合せ<R: RangeExpression>(ofCount sizes: R) -> CombinationsSequence<Self>
  where R.Bound == Int {
    combinations(ofCount: sizes)
  }
}
