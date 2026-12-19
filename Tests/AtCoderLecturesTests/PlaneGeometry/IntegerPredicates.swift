public enum Turn2D {
  case counterclockwise, clockwise, behind, onSegment, beyond
}

public enum PointLocation: Hashable {
  case inside, boundary, outside
}

public enum SegmentIntersectionCount {
  case zero, one, infinite
}

extension SIMD2 where Scalar: FixedWidthInteger & SignedInteger {
  public func isParallel(to other: Self) -> Bool {
    cross(other) == 0
  }

  public func isPerpendicular(to other: Self) -> Bool {
    dot(other) == 0
  }

  /// 有向線分 self → b に対する p の位置。両端点は onSegment に含める。
  public func ccw(_ b: Self, _ p: Self) -> Turn2D {
    precondition(self != b)
    let sign = orientation(b, p)
    if sign > 0 { return .counterclockwise }
    if sign < 0 { return .clockwise }
    let start = x == b.x ? y : x
    let end = x == b.x ? b.y : b.x
    let value = x == b.x ? p.y : p.x
    if value < Swift.min(start, end) { return start < end ? .behind : .beyond }
    if value > Swift.max(start, end) { return start < end ? .beyond : .behind }
    return .onSegment
  }

  public func location(inTriangle a: Self, _ b: Self, _ c: Self) -> PointLocation {
    let winding = a.orientation(b, c)
    precondition(winding != 0)
    let u = a.orientation(b, self) * winding
    let v = b.orientation(c, self) * winding
    let w = c.orientation(a, self) * winding
    let least = Swift.min(u, v, w)
    if least < 0 { return .outside }
    return least == 0 ? .boundary : .inside
  }
}

public func segmentIntersectionCount<S: SIMDScalar & FixedWidthInteger & SignedInteger>(
  _ lhs: (SIMD2<S>, SIMD2<S>),
  _ rhs: (SIMD2<S>, SIMD2<S>)
) -> SegmentIntersectionCount {
  guard segmentsIntersect(lhs, rhs) else { return .zero }
  let (a, b) = lhs
  let (c, d) = rhs
  guard a != b, c != d, a.orientation(b, c) == 0, a.orientation(b, d) == 0 else {
    return .one
  }
  let axis = a.x == b.x ? 1 : 0
  let lower = max(min(a[axis], b[axis]), min(c[axis], d[axis]))
  let upper = min(max(a[axis], b[axis]), max(c[axis], d[axis]))
  return lower < upper ? .infinite : .one
}
