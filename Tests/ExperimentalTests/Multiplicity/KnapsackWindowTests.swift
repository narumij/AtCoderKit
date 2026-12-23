import AlgorithmsExtra
import XCTest

final class KnapsackWindowTests: XCTestCase {
  private struct Item {
    let weight: Int
    let value: Int
  }

  // 容量ごとに、その容量以下で得られる最大価値を持つ。
  private static func adding(_ item: Item, to previous: [Int]) -> [Int] {
    var next = previous
    for c in previous.indices where c >= item.weight {
      next[c] = max(previous[c], previous[c - item.weight] + item.value)
    }
    return next
  }

  func testMaximumLosesInformation() {
    let a = [0, 1, 9], b = [0, 2, 9]
    // 重さ2・価値9の品物と、重さ1・価値1または2の品物を持つ場合。
    let item = Item(weight: 1, value: 5)
    XCTAssertNotEqual(a, b)
    XCTAssertEqual(Self.adding(item, to: a), [0, 5, 9])
    XCTAssertEqual(Self.adding(item, to: b), [0, 5, 9])
  }

  func testMinimumLosesInformation() {
    // 重さをちょうど満たす最小費用。重さ2の費用は1、重さ1の費用は5または6。
    func addingOne(cost: Int, to old: [Int]) -> [Int] {
      [old[0], min(old[1], old[0] + cost), min(old[2], old[1] + cost)]
    }
    XCTAssertEqual(addingOne(cost: 2, to: [0, 5, 1]), [0, 2, 1])
    XCTAssertEqual(addingOne(cost: 2, to: [0, 6, 1]), [0, 2, 1])
  }

  // 入ってきた側は追加順、出ていく側は逆順にDPを積む。
  private struct Window {
    let empty: [Int]
    var incoming: [(item: Item, best: [Int])] = []
    var outgoing: [[Int]] = []

    init(capacity: Int) {
      empty = Array(repeating: 0, count: capacity + 1)
    }

    mutating func append(_ item: Item) {
      let table = adding(item, to: incoming.last?.best ?? empty)
      incoming.append((item, table))
    }

    mutating func removeFirst() {
      if outgoing.isEmpty {
        while let entry = incoming.popLast() {
          let table = adding(entry.item, to: outgoing.last ?? empty)
          outgoing.append(table)
        }
      }
      outgoing.removeLast()
    }

    var best: Int {
      let left = outgoing.last ?? empty
      let right = incoming.last?.best ?? empty
      return zip(left, right.reversed()).map(+).max()!
    }
  }

  func testSlidingMaximumAgainstAllSubsets() {
    let items = [
      Item(weight: 2, value: 9), Item(weight: 1, value: 1), Item(weight: 1, value: 5),
      Item(weight: 3, value: 10), Item(weight: 2, value: 9), Item(weight: 1, value: 2),
      Item(weight: 5, value: 20), Item(weight: 3, value: 7), Item(weight: 2, value: 6),
    ]
    for width in 1...items.count {
      var windows = (0...10).map { Window(capacity: $0) }
      for i in items.indices {
        let slice = items[max(0, i + 1 - width)...i]
        let totals = slice.reduceSubsets((weight: 0, value: 0)) { total, item in
          (total.weight + item.weight, total.value + item.value)
        }
        for capacity in windows.indices {
          if i >= width { windows[capacity].removeFirst() }
          windows[capacity].append(items[i])
          let expected = totals.lazy.filter { $0.weight <= capacity }.map(\.value).max()!
          XCTAssertEqual(windows[capacity].best, expected)
        }
      }
    }
  }
}
