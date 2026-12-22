import Foundation

@main struct IdleTests {
  static func main() {
    var policy = IdleRefresh()
    func due(_ now: Double, idle: Double = 90, visible: Bool = true,
             awake: Bool = true, unlocked: Bool = true) -> Bool {
      policy.isDue(now: now, idle: idle, visible: visible, awake: awake, unlocked: unlocked)
    }
    precondition(!due(100, idle: 20))
    precondition(!due(100, visible: false))
    precondition(!due(100, awake: false))
    precondition(!due(100, unlocked: false))
    precondition(due(100, idle: 50))
    precondition(!due(135))
    precondition(due(150))
    precondition(!due(210, idle: 5))
    precondition(due(255, idle: 50))
    print("PASS Touch Bar idle timing, hidden strip, sleeping display and locked session")
  }
}
