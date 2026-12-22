import AlgorithmsExtra

/// n 個の要素を名前のない組に分け、各要素の所属を入力順に返す。
/// 組番号は初めて現れた順に 0 から振る。例えば 001 と 110 は 001 だけを返す。
@inlinable
public func partitionLabels(ofCount n: Int) -> some Sequence<[Int]> {
  // (astra) 次の候補を決めるには、既に使った組の数だけで足りる。
  (0..<n).lazy.flatTransduce(0) { groups, _ in
    (0...groups).lazy.map { label in
      (label == groups ? groups + 1 : groups, label)
    }
  }.lazy.map { $0.outputs }
}
