import Algorithms

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

public extension Collection {
  /// 空集合を含む全部分集合。indices.combinations で同じ値の別の位置を区別する。
  ///
  ///     Array([7, 7].allSubsets())  // [[], [0], [1], [0, 1]]
  func allSubsets() -> CombinationsSequence<Indices> {
    indices.combinations(ofCount: 0...)
  }

  /// 全部分集合。使い方は `allSubsets()` を参照。
  @available(*, deprecated, renamed: "allSubsets()")
  func 全部分集合() -> CombinationsSequence<Indices> {
    allSubsets()
  }

  /// ビット全探索。先頭から i 番目の要素を下位から i ビット目に対応させる（0 始まり）。
  /// 空集合の 0 を含む。範囲の上端 2^count が Int に収まること。
  ///
  ///     Array([7, 7].bitMasks())  // [0, 1, 2, 3]
  func bitMasks() -> Range<Int> {
    let n = count
    precondition(n < Int.bitWidth - 1)
    return 0..<(1 << n)
  }

  /// ビット全探索。整数マスクは `bitMasks()`、添字の配列は `allSubsets()` で列挙する。
  @available(*, deprecated, renamed: "bitMasks()")
  func ビット全探索() -> Range<Int> {
    bitMasks()
  }

  /// 異なる k 個の添字を昇順に選ぶ。ABC328 E では辺を n - 1 本選ぶ。
  ///
  ///     Array([7, 8, 9].indexCombinations(ofCount: 2))  // [[0, 1], [0, 2], [1, 2]]
  func indexCombinations(ofCount k: Int) -> CombinationsSequence<Indices> {
    indices.combinations(ofCount: k)
  }

  /// 添字の組合せ。使い方は `indexCombinations(ofCount:)` を参照。
  @available(*, deprecated, renamed: "indexCombinations(ofCount:)")
  func 添字の組合せ(ofCount k: Int) -> CombinationsSequence<Indices> {
    indexCombinations(ofCount: k)
  }

  /// k 個の要素を位置の順に選ぶ。値が同じでも位置が異なれば別に数える。
  ///
  ///     Array([7, 8, 9].combinations(ofCount: 2))  // [[7, 8], [7, 9], [8, 9]]
  @available(*, deprecated, renamed: "combinations(ofCount:)")
  func 組合せ(ofCount k: Int) -> CombinationsSequence<Self> {
    combinations(ofCount: k)
  }

  /// 全順列。同じ値の入れ替えも列挙する。
  ///
  ///     Array([1, 2].permutations())  // [[1, 2], [2, 1]]
  @available(*, deprecated, renamed: "permutations()")
  func 順列() -> PermutationsSequence<Self> {
    permutations()
  }

  /// 円環の隣接ペア。cycled を先頭の再出現までに制限し、末尾と先頭の組も含める。
  ///
  ///     [1, 2, 3].circularAdjacentPairs()  // [(1, 2), (2, 3), (3, 1)]
  func circularAdjacentPairs() -> [(Element, Element)] {
    Array(cycled().prefix(count + 1).adjacentPairs())
  }

  /// 円環の隣接ペア。使い方は `circularAdjacentPairs()` を参照。
  @available(*, deprecated, renamed: "circularAdjacentPairs()")
  func 円環の隣接ペア() -> [(Element, Element)] {
    circularAdjacentPairs()
  }
}

public extension Collection where Element: Hashable {
  /// 重複を除いた順列。同じ値の入れ替えを一度だけ数える。
  ///
  ///     Array([1, 1, 2].uniquePermutations())  // [[1, 1, 2], [1, 2, 1], [2, 1, 1]]
  @available(*, deprecated, renamed: "uniquePermutations()")
  func 重複を除いた順列() -> UniquePermutationsSequence<Self> {
    uniquePermutations()
  }
}

/// 直積。二つ目の列は、最初の列の要素ごとに先頭から読み直す。
///
///     Array(product(0..<2, 0..<2))  // [(0, 0), (0, 1), (1, 0), (1, 1)]
@available(*, deprecated, renamed: "product(_:_:)")
public func 直積<A: Sequence, B: Collection>(_ a: A, _ b: B) -> Product2Sequence<A, B> {
  product(a, b)
}

/// 8 近傍の相対座標。product で作った 3 × 3 の位置から中心を除く。
///
///     for (dy, dx) in eightNeighborOffsets() { print(y + dy, x + dx) }
public func eightNeighborOffsets() -> [(Int, Int)] {
  product(-1...1, -1...1).filter { $0 != (0, 0) }
}

/// 8 近傍。使い方は `eightNeighborOffsets()` を参照。
@available(*, deprecated, renamed: "eightNeighborOffsets()")
public func 八近傍() -> [(Int, Int)] {
  eightNeighborOffsets()
}

/// 4 近傍の相対座標。上下左右の順。8 近傍は `eightNeighborOffsets()`。
///
///     for (dy, dx) in fourNeighborOffsets() where grid.indices.contains(y + dy) { … }
public func fourNeighborOffsets() -> [(Int, Int)] {
  [(-1, 0), (1, 0), (0, -1), (0, 1)]
}

/// 4 近傍。使い方は `fourNeighborOffsets()` を参照。
@available(*, deprecated, renamed: "fourNeighborOffsets()")
public func 四近傍() -> [(Int, Int)] {
  fourNeighborOffsets()
}

public func diagonalNeighborOffsets() -> [(Int, Int)] {
  [(-1, -1), (-1, 1), (1, -1), (1, 1)]
}

@available(*, deprecated, renamed: "diagonalNeighborOffsets()")
public func 斜め四近傍() -> [(Int, Int)] {
  diagonalNeighborOffsets()
}

public extension Collection {
  /// 包除原理で和集合の大きさを求める。各組の共通部分の大きさを渡す。
  /// combinations で空集合を除き、奇数個なら加算、偶数個なら減算する。
  ///
  ///     [2, 3].inclusionExclusion { 6 / $0.reduce(1, *) }  // 1...6 の 2 または 3 の倍数は 4 個
  func inclusionExclusion(_ intersectionSize: ([Element]) -> Int) -> Int {
    combinations(ofCount: 1...).reduce(0) { total, subset in
      let size = intersectionSize(subset)
      return subset.count.isMultiple(of: 2) ? total - size : total + size
    }
  }

  /// 包除原理。使い方は `inclusionExclusion(_:)` を参照。
  @available(*, deprecated, renamed: "inclusionExclusion(_:)")
  func 包除原理(_ intersectionSize: ([Element]) -> Int) -> Int {
    inclusionExclusion(intersectionSize)
  }
}

public extension Collection where Element == Int {
  /// 逆順列。0..<count の順列 p から、各値が先頭から何番目にあるかを求める。
  /// 1 始まりの入力は、各値から 1 を引いてから渡す。
  ///
  ///     [2, 0, 1].inversePermutation()  // [1, 2, 0]
  func inversePermutation() -> [Int] {
    var inverse = Array(repeating: -1, count: count)
    for (i, value) in enumerated() {
      precondition(inverse[value] == -1)
      inverse[value] = i
    }
    return inverse
  }

  /// 逆順列。使い方は `inversePermutation()` を参照。
  @available(*, deprecated, renamed: "inversePermutation()")
  func 逆順列() -> [Int] {
    inversePermutation()
  }
}

public extension FixedWidthInteger {
  /// 部分マスク列挙。非負のマスクで立っているビットだけを使う整数を降順に返す。
  /// 元のマスクと 0 を含む。0 を除くときは prefix(while:) を使う。
  ///
  ///     Array(0b1010.submasks())  // [10, 8, 2, 0]
  func submasks() -> some Sequence<Self> {
    precondition(self >= 0)
    return sequence(first: self) { sub in
      sub == 0 ? nil : (sub - 1) & self
    }
  }

  /// 部分マスク列挙。使い方は `submasks()` を参照。
  @available(*, deprecated, renamed: "submasks()")
  func 部分マスク列挙() -> some Sequence<Self> {
    submasks()
  }
}

public extension Collection {
  /// 空でない連続部分列を短い順、同じ長さなら左から順に列挙する。
  /// 長さごとに windows を使い、全区間を一度に配列にせずに返す。
  ///
  ///     [1, 2, 3].allSubarrays().map { Array($0) }
  ///     // [[1], [2], [3], [1, 2], [2, 3], [1, 2, 3]]
  func allSubarrays() -> some Sequence<SubSequence> {
    (0..<count).lazy.flatMap { windows(ofCount: $0 + 1) }
  }

  /// 全連続部分列。使い方は `allSubarrays()` を参照。
  @available(*, deprecated, renamed: "allSubarrays()")
  func 全連続部分列() -> some Sequence<SubSequence> {
    allSubarrays()
  }
}
