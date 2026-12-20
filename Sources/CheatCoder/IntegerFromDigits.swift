public extension FixedWidthInteger {
  /// Reads nonempty numeric digits most significant first. Returns nil on invalid input or overflow.
  /// The radix must be at least 2. Runs in O(n) time and O(1) extra space.
  ///
  ///     Int(digits: [3, 2, 1], radix: 10)  // 321
  init?(digits: some Sequence<Int>, radix: Int) {
    guard radix >= 2 else { return nil }
    var value: Self = 0
    var hasDigit = false
    for digit in digits {
      guard digit >= 0, digit < radix, let d = Self(exactly: digit) else { return nil }
      if value != 0 {
        guard let base = Self(exactly: radix) else { return nil }
        let (product, overflow) = value.multipliedReportingOverflow(by: base)
        guard !overflow else { return nil }
        value = product
      }
      let (sum, overflow) = value.addingReportingOverflow(d)
      guard !overflow else { return nil }
      value = sum
      hasDigit = true
    }
    guard hasDigit else { return nil }
    self = value
  }

  /// 上位桁から数値を並べた列を整数に戻す。基数は2以上。空列、不正な桁、桁あふれなら nil。
  /// 下位桁が先に来る入力は逆順にして渡す。
  ///
  ///     UInt64(桁列: [1, 0, 1, 1].reversed(), 基数: 2)  // 13
  @available(*, deprecated, renamed: "init(digits:radix:)")
  init?(桁列 digits: some Sequence<Int>, 基数 radix: Int) {
    self.init(digits: digits, radix: radix)
  }
}
