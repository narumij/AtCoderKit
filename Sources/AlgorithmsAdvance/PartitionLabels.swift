import AlgorithmsExtra

/// n 個の要素を名前のない組に分け、各要素の所属を入力順に返す。
/// 組番号は初めて現れた順に 0 から振る。例えば 001 と 110 は 001 だけを返す。
@inlinable
public func partitionLabels(ofCount n: Int) -> some Sequence<[Int]> {
  (0..<n).flatSelections { (labels: [Int], _) in
    let newGroup = (labels.max() ?? -1) + 1
    return 0...newGroup
  }
}
