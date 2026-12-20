/// 左側の各要素について右側の列を作り直す。右側を配列に保存しない。
func product<Left: Sequence, Right: Sequence>(
  _ left: Left,
  restarting makeRight: @escaping () -> Right
) -> some Sequence<(Left.Element, Right.Element)> {
  left.lazy.flatMap { x in makeRight().lazy.map { (x, $0) } }
}
