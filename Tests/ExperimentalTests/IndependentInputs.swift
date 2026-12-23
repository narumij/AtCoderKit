// Generate test inputs independently of flatCollect and repeatedPermutations.
func independentInputs<T>(_ options: [T], length: Int) -> [[T]] {
  (0..<length).reduce([[]] as [[T]]) { prefixes, _ in
    prefixes.flatMap { prefix in options.map { prefix + [$0] } }
  }
}
