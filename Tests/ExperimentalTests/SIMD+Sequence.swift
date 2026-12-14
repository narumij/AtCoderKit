extension SIMD {

  @inlinable
  public func makeIterator() -> some IteratorProtocol<Scalar> {
    indices.lazy.map { self[$0] }.makeIterator()
  }
}

extension SIMD2: @retroactive Sequence {}
extension SIMD3: @retroactive Sequence {}
extension SIMD4: @retroactive Sequence {}
