func independentInputs<T>(_ options: [T], length: Int) -> [[T]] {
  guard length > 0 else { return [[]] }
  let tails = independentInputs(options, length: length - 1)
  return options.flatMap { head in tails.map { [head] + $0 } }
}
