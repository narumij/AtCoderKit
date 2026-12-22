import AlgorithmsExtra

/// 各軸の幅を指定し、直積の辞書順で下から p/q の位置にある列を返す。
/// 総数を T として 1 始まりの ceil(pT/q) 番目を選び、各桁は 0 始まりで返す。
/// 0 < p <= q かつ全ての幅が正の場合だけ定義する。軸がなければ空列を返す。
/// 総数を計算せず、軸数 n に対して O(n) 時間、出力を含め O(n) 領域。
public func productQuantile(
  _ widths: some Sequence<Int>, numerator p: Int, denominator q: Int
) -> [Int]? {
  guard p > 0, p <= q else { return nil }
  return widths.maybeTransduce(p) { carry, width -> (Int, Int)? in
    guard width > 0 else { return nil }
    return quantileDigit(carry, width: width, denominator: q)
  }?.outputs
}

// (astra) carry は 1...q。区切りに一致した場合は左の枝の最後を選ぶ。
private func quantileDigit(_ carry: Int, width: Int, denominator q: Int) -> (Int, Int) {
  let scaled = Int128(carry) * Int128(width) - 1
  let (digit, remainder) = scaled.quotientAndRemainder(dividingBy: Int128(q))
  return (Int(remainder) + 1, Int(digit))
}

/// 直積の異なる非空接頭辞を各 1 回ずつ辞書順に並べ、1 始まりの ceil(pT/q) 番目を返す。
/// T は全ての長さを合わせた件数。各桁は 0 始まり。同じ接頭辞は子孫より前に並ぶ。
/// 幅の列が空、幅が非正、または 0 < p <= q を満たさない場合は nil。
/// 総数を計算せず、軸数 n に対して O(n) 時間、出力を含め O(n) 領域。
public func productPrefixQuantile(
  _ widths: [Int], numerator p: Int, denominator q: Int
) -> [Int]? {
  guard !widths.isEmpty, p > 0, p <= q else { return nil }
  let initial = (carry: p, excess: Int128.zero)
  let digits = widths.maybeTransduce(initial) { state, width -> ((Int, Int128), Int)? in
    guard width > 0 else { return nil }
    let (carry, digit) = quantileDigit(state.carry, width: width, denominator: q)
    return ((carry, state.excess + Int128(q - carry)), digit)
  }
  guard case (let state, var path)? = digits else { return nil }

  for _ in 0..<Int(state.excess / Int128(q)) {
    let digit = path.removeLast()
    if digit > 0 {
      path.append(digit - 1)
      while path.count < widths.count { path.append(widths[path.count] - 1) }
    }
  }
  return path
}
