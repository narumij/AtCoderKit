extension Array {
  /// 各座標が自分以下の全要素を集約する。末尾の軸が最も速く動く。
  /// 各軸長は正、積は要素数に等しいこと。combine は結合的かつ可換。
  mutating func formProductPrefixes(
    shape: [Int], _ combine: (Element, Element) -> Element
  ) {
    precondition(shape.allSatisfy { $0 > 0 } && shape.reduce(1, *) == count)
    var step = 1
    for length in shape.reversed() where length > 1 {
      let block = step * length
      for start in stride(from: 0, to: count, by: block) {
        for i in (start + step)..<(start + block) {
          self[i] = combine(self[i - step], self[i])
        }
      }
      step = block
    }
  }
}
