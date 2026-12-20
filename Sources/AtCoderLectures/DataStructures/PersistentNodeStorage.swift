/// 永続木の各版が共有するノードを追記する。増設時に既存のノードを移動しない。
struct PersistentNodeStorage<Node: ~Copyable>: ~Copyable {
  private struct Bucket {
    let previous: UnsafeMutablePointer<Bucket>?
    let capacity: Int
    var used: Int
  }

  private var newest: UnsafeMutablePointer<Bucket>?
  private(set) var count = 0

  init(capacity: Int) {
    if capacity > 0 { reserve(capacity) }
  }

  // ヘッダの直後を Node のアライメントに合わせる。
  private static var offset: Int {
    let a = MemoryLayout<Node>.alignment
    return (MemoryLayout<Bucket>.stride + a - 1) & ~(a - 1)
  }

  private static func nodes(_ bucket: UnsafeMutablePointer<Bucket>) -> UnsafeMutablePointer<Node> {
    UnsafeMutableRawPointer(bucket).advanced(by: offset).assumingMemoryBound(to: Node.self)
  }

  private mutating func reserve(_ capacity: Int) {
    let bytes = Self.offset + MemoryLayout<Node>.stride * capacity
    let alignment = max(MemoryLayout<Bucket>.alignment, MemoryLayout<Node>.alignment)
    let raw = UnsafeMutableRawPointer.allocate(byteCount: bytes, alignment: alignment)
    let bucket = raw.bindMemory(to: Bucket.self, capacity: 1)
    bucket.initialize(to: Bucket(previous: newest, capacity: capacity, used: 0))
    raw.advanced(by: Self.offset).bindMemory(to: Node.self, capacity: capacity)
    newest = bucket
  }

  mutating func append(_ node: consuming Node) -> UnsafeMutablePointer<Node> {
    if newest == nil || newest!.pointee.used == newest!.pointee.capacity {
      reserve(max(16, count))
    }
    let bucket = newest!
    let slot = Self.nodes(bucket) + bucket.pointee.used
    slot.initialize(to: node)
    bucket.pointee.used += 1
    count += 1
    return slot
  }

  deinit {
    var current = newest
    while let bucket = current {
      current = bucket.pointee.previous
      Self.nodes(bucket).deinitialize(count: bucket.pointee.used)
      bucket.deinitialize(count: 1)
      UnsafeMutableRawPointer(bucket).deallocate()
    }
  }
}
