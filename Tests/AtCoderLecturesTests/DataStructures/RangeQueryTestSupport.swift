import AtCoderLectures

enum StringConcat: RangeQueryOperator {
  static func op(_ x: String, _ y: String) -> String { x + y }
}

enum IntegerSum: RangeQueryOperator {
  static func op(_ x: Int, _ y: Int) -> Int { x + y }
}

final class LifetimeTracker {
  var alive = 0
}

final class TrackedValue {
  let value: Int
  let tracker: LifetimeTracker

  init(_ value: Int, _ tracker: LifetimeTracker) {
    self.value = value
    self.tracker = tracker
    tracker.alive += 1
  }

  deinit { tracker.alive -= 1 }
}

enum KeepLeft: RangeQueryOperator {
  static func op(_ x: TrackedValue, _ y: TrackedValue) -> TrackedValue { x }
}

enum TrackedMinimum: RangeQueryOperator {
  static func op(_ x: TrackedValue, _ y: TrackedValue) -> TrackedValue { y.value < x.value ? y : x }
}
