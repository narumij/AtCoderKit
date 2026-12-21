import AtCoderKit
import CheatCoder
import XCTest

final class EnumerationTests: XCTestCase {
  func test_enumeratedRestartsAtZeroAndIndexedPreservesSliceIndices() {
    let s = [10, 20, 30, 40, 50][2...]
    XCTAssertEqual(s.enumerated().map { $0.0 }, [0, 1, 2])
    XCTAssertEqual(s.indexed().map { $0.0 }, [2, 3, 4])
    for (i, element) in s.indexed() {
      XCTAssertEqual(s[i], element)
    }
  }

  func test_subsetsDistinguishPositionsAndIncludeEmptySet() {
    XCTAssertEqual(Array([7, 7].allSubsets()), [[], [0], [1], [0, 1]])
    XCTAssertEqual(Array([Int]().allSubsets()), [[]])
  }

  func test_indexCombinationsUseOriginalIndices() {
    let a = [0, 7, 7, 9][1...]
    XCTAssertEqual(Array(a.indexCombinations(ofCount: 2)), [[1, 2], [1, 3], [2, 3]])
  }

  func test_circularPairsCloseTheLoop() {
    XCTAssertTrue([Int]().circularAdjacentPairs().isEmpty)
    let pairs = [1, 2, 3].circularAdjacentPairs()
    XCTAssertEqual(pairs.map { $0.0 }, [1, 2, 3])
    XCTAssertEqual(pairs.map { $0.1 }, [2, 3, 1])
    XCTAssertEqual([7].circularAdjacentPairs().map { $0.1 }, [7])
  }

  func test_eightNeighborsExcludeTheCenter() {
    let offsets = eightNeighborOffsets()
    XCTAssertEqual(offsets.count, 8)
    XCTAssertEqual(Set(offsets.map { $0 * 3 + $1 }), [-4, -3, -2, -1, 1, 2, 3, 4])
  }

  func test_inclusionExclusionCountsMultiplesOnce() {
    XCTAssertEqual([2, 3, 5].inclusionExclusion { 30 / $0.reduce(1, *) }, 22)
    XCTAssertEqual([Int]().inclusionExclusion { _ in XCTFail(); return 0 }, 0)
  }

  func test_inversePermutationUsesOffsets() {
    XCTAssertEqual([Int]().inversePermutation(), [])
    XCTAssertEqual([9, 2, 0, 1].dropFirst().inversePermutation(), [1, 2, 0])
  }

  func test_bitMasksComposeWithSubmasks() {
    let subsets = [7, 7].bitMasks().map { Array($0.submasks()) }
    XCTAssertEqual(subsets, [[0], [1, 0], [2, 0], [3, 2, 1, 0]])
  }

  func test_submasksIncludeMaskAndZeroOnce() {
    XCTAssertEqual(Array(0.submasks()), [0])
    XCTAssertEqual(Array(0b1010.submasks()), [10, 8, 2, 0])
    XCTAssertEqual(Array(UInt8(128).submasks()), [128, 0])
  }

  func test_allSubarraysByLengthThenStartIndex() {
    XCTAssertTrue(Array([Int]().allSubarrays()).isEmpty)
    let slices = [0, 1, 2, 3].dropFirst().allSubarrays()
    XCTAssertEqual(slices.map { Array($0) }, [[1], [2], [3], [1, 2], [2, 3], [1, 2, 3]])
    XCTAssertEqual(slices.map { $0.startIndex }, [1, 2, 3, 1, 2, 1])
  }

  func test_fourNeighborsAreTheOrthogonalHalfOfEight() {
    let four = fourNeighborOffsets()
    XCTAssertEqual(four.count, 4)
    XCTAssertTrue(four.allSatisfy { abs($0.0) + abs($0.1) == 1 })
    let eight = Set(eightNeighborOffsets().map { $0 * 3 + $1 })
    XCTAssertTrue(Set(four.map { $0 * 3 + $1 }).isSubset(of: eight))
  }

  func test_bitSearchAliasEnumeratesAllMasks() {
    XCTAssertEqual(Array([5, 6, 7].bitMasks()), Array(0..<8))
    XCTAssertEqual(Array([Int]().bitMasks()), [0])
  }

  @available(*, deprecated)
  func testValueSubsets() {
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 0...)), [[], [7], [7], [7, 7]])
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 1...)), [[7], [7], [7, 7]])
    XCTAssertEqual(Array([7, 7].組合せ(ofCount: 2)), [[7, 7]])
    let values = [3, 2, 1].組合せ(ofCount: 1...).compactMap { Int(桁列: $0, 基数: 10) }
    XCTAssertEqual(values.sorted(), [1, 2, 3, 21, 31, 32, 321])
  }
}
