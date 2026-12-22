public extension FixedWidthInteger {
  /// Reads nonempty numeric digits most significant first. Returns nil on invalid input or overflow.
  /// The radix must be at least 2. Runs in O(n) time and O(1) extra space.
  ///
  /// ```swift
  /// Int(digits: [3, 2, 1], radix: 10)  // 321
  /// ```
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

  /// 上位から並べた桁列の整数への変換
  ///
  /// 基数 b の表記で数 x の右端に数字 d を付けると、元の各桁の位が一つ上がり、値は bx + d となる。
  /// 二進数の 1011 を左から読むと、値は 1、2、5、11 の順に変わる。
  /// 基数が 2 未満の場合、空列、範囲外の桁、桁あふれの場合は nil を返す。
  ///
  /// ```swift
  /// Int(digits: [1, 0, 1, 1], radix: 2)  // 11
  /// ```
  @available(*, deprecated, renamed: "init(digits:radix:)")
  init?(桁列 digits: some Sequence<Int>, 基数 radix: Int) {
    self.init(digits: digits, radix: radix)
  }
}
