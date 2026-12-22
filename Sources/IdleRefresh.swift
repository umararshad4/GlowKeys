struct IdleRefresh {
  private var nextRefresh = 0.0

  // macOS starts dimming at 60 seconds even when keyboard lighting is set to Never.
  mutating func isDue(now: Double, idle: Double, visible: Bool,
                      awake: @autoclosure () -> Bool, unlocked: @autoclosure () -> Bool) -> Bool {
    guard visible, idle >= 45, now >= nextRefresh, awake(), unlocked() else { return false }
    nextRefresh = now + 45
    return true
  }
}
