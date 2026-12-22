/// 穴も自己交差もない単純多角形。座標差、外積、面積の累積は Scalar に収まること。
public struct SimplePolygon<Scalar: SIMDScalar & FixedWidthInteger & SignedInteger> {
  public typealias Point = SIMD2<Scalar>
  private let vertices: [Point]

  /// 頂点順はどちらでもよい。末尾に始点を重ねてもよい。
  public init(_ points: [Point]) {
    var v = points
    if !v.isEmpty && v.first == v.last { v.removeLast() }
    precondition(v.count >= 3)
    let area = v.twiceSignedArea()
    precondition(area != 0)
    if area < 0 { v.reverse() }
    vertices = v
  }

  public func location(of p: Point) -> PointLocation {
    var inside = false
    var a = vertices.last!
    for b in vertices {
      let side = a.orientation(b, p)
      if side == 0 && min(a.x, b.x) <= p.x && p.x <= max(a.x, b.x)
        && min(a.y, b.y) <= p.y && p.y <= max(a.y, b.y)
      {
        return .boundary
      }
      // (astra) 水平な半直線との交差を数える。辺の下端を含め、上端を除く。
      if (a.y > p.y) != (b.y > p.y) && (side > 0) == (b.y > a.y) {
        inside.toggle()
      }
      a = b
    }
    return inside ? .inside : .outside
  }

  /// 線分が通る領域をすべて返す。O(n)。
  public func locations(of segment: (Point, Point)) -> Set<PointLocation> {
    let (a, b) = segment
    var result: Set<PointLocation> = [location(of: a), location(of: b)]
    if a == b { return result }
    for i in vertices.indices {
      let u = vertices[(i + vertices.count - 1) % vertices.count]
      let v = vertices[i]
      let w = vertices[(i + 1) % vertices.count]
      if a.ccw(b, v) == .onSegment {
        result.insert(.boundary)
        let turn = u.orientation(v, w)
        for p in [a, b] where p != v {
          let incoming = u.orientation(v, p)
          let outgoing = v.orientation(w, p)
          // (astra) 凹頂点では片方の辺の左側に入るだけで内部に進む。
          let side = turn < 0 ? max(incoming, outgoing) : min(incoming, outgoing)
          if side > 0 { result.insert(.inside) }
          if side < 0 { result.insert(.outside) }
        }
      }
      if a.orientation(b, v) * a.orientation(b, w) < 0 {
        let first = v.orientation(w, a)
        let last = v.orientation(w, b)
        if first * last <= 0 {
          result.insert(.boundary)
          if max(first, last) > 0 { result.insert(.inside) }
          if min(first, last) < 0 { result.insert(.outside) }
        }
      }
    }
    return result
  }

  /// 境界の接触も交差とする。O(nm)。
  public func intersects(_ other: Self) -> Bool {
    if location(of: other.vertices[0]) != .outside || other.location(of: vertices[0]) != .outside {
      return true
    }
    var a = vertices.last!
    for b in vertices {
      var c = other.vertices.last!
      for d in other.vertices {
        if segmentsIntersect((a, b), (c, d)) { return true }
        c = d
      }
      a = b
    }
    return false
  }

  /// 境界を含めて全辺が収まるかを判定する。O(nm)。
  public func contains(_ other: Self) -> Bool {
    var a = other.vertices.last!
    for b in other.vertices {
      if locations(of: (a, b)).contains(.outside) { return false }
      a = b
    }
    return true
  }
}
