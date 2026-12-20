/// 非負整数を表すのに必要なビット数。0 では 0 を返す。
@inlinable
func bitLength(_ value: Int) -> Int {
  Int.bitWidth - value.leadingZeroBitCount
}
