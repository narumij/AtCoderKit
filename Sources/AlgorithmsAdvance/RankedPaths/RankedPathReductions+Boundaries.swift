extension RankedPathReductions {
  /// start..<r の集計値が条件を満たす最大の r。空区間で真、右に広げて偽になれば以後も偽とする。
  public func maxRight(from start: Int, while accepts: (Value) -> Bool) -> Int? {
    let size = count(root)
    guard (0...size).contains(start), accepts(identity) else { return nil }
    return scan(start..<size, size: size, ordered: children,
                append: combine, while: accepts).end
  }

  /// l..<end の集計値が条件を満たす最小の l。空区間で真、左に広げて偽になれば以後も偽とする。
  public func minLeft(before end: Int, while accepts: (Value) -> Bool) -> Int? {
    let size = count(root)
    guard (0...size).contains(end), accepts(identity) else { return nil }
    // (astra) 逆順の順位で右へ進む。元の列の左に追加するので結合の引数も反転する。
    let reversed = scan((size - end)..<size, size: size, ordered: { children($0).reversed() },
                        append: { combine($1, $0) }, while: accepts)
    return size - reversed.end
  }
}
