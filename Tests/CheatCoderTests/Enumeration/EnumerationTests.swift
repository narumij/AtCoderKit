import AtCoderKit
import CheatCoder
import XCTest

final class EnumerationTests: XCTestCase {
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

  func test_bitSearchAliasEnumeratesAllMasks() {
    XCTAssertEqual(Array([5, 6, 7].bitMasks()), Array(0..<8))
    XCTAssertEqual(Array([Int]().bitMasks()), [0])
  }
}
