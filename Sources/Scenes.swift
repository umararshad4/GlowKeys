import AppKit

extension Flight {
  func setScene(_ s: Settings) {
    scene = s.scene
    planets = s.planets
    aliens = s.aliens
    bodyTint = s.body
    wingTint = s.wing
    flameTint = s.flame
    stars = s.stars
    density = s.density
    badge = s.badge
    speed = s.speed
    sky = s.sky ?? 0x351455
    accent = s.accent ?? 0x69f2de
    aim = nil
    kingUntil = -1
    needsDisplay = true
    setAccessibilityLabel(Self.describe(scene))
  }
  static func describe(_ scene: Scene) -> String {
    switch scene {
    case .dragon: return "Flying dragon. Tap to breathe fire."
    case .phoenix: return "Flying phoenix. Tap it to fan the flames, or tap the sky to guide it."
    case .whale: return "Cosmic whale. Tap it to spout stardust, or tap the sky to guide it."
    case .jellyfish: return "Neon jellyfish. Tap it to pulse its glow, or tap the sky to guide it."
    default: return "\(scene.rawValue.capitalized) animation. Tap to send a ripple."
    }
  }
  func landscape(_ w: CGFloat, _ t: CGFloat) {
    let ctx = NSGraphicsContext.current!.cgContext
    switch scene {
    case .jungle: jungle(w, t)
    case .desert: desert(w, t)
    case .earth: earth(w, t)
    case .planets: planetsScene(w, t)
    case .aurora, .waves:
      let curtain = scene == .aurora
      let lines = density + 2
      for n in 0..<lines {
        let k = CGFloat(n)
        let line = NSBezierPath()
        for x in stride(from: CGFloat(0), through: w + 3, by: 3) {
          let phase = x * 0.029 + t * (1 + k * 0.08) + k * 0.45
          let y = 11 + sin(phase) * 5 + cos(x * 0.06 - t + k * 0.28) * 2 + k * 1.3
          if curtain {
            ctx.setFillColor(ink(accent, 0.09 + 0.05 * sin(x + t)).cgColor)
            ctx.fill(CGRect(x: x, y: y, width: 3, height: 9 + 4 * sin(phase * 3)))
          }
          if x == 0 { line.move(to: pt(x, y)) } else { line.line(to: pt(x, y)) }
        }
        ink(accent, 0.45 + k * 0.065).setStroke()
        line.lineWidth = curtain ? 1.2 : 0.7
        line.stroke()
        if !curtain {
          line.line(to: pt(w, 0))
          line.line(to: .zero)
          line.close()
          ink(accent, 0.08).setFill()
          line.fill()
        }
      }
    case .fireflies:
      for i in 0..<density * 15 {
        let j = CGFloat(i)
        let x = (j * 79.1).truncatingRemainder(dividingBy: w) + sin(t + j) * 8
        let y = 14 + sin(j * 43.2 + t * 0.8) * 11
        let a = 0.58 + 0.4 * cos(t * 2 + j * 8)
        dot(x, y, 7, accent, 0.12 * a)
        dot(x, y, 3, accent, 0.38 * a)
        dot(x, y, 1.35, accent, a)
      }
    case .meteors:
      for i in 0..<density * 4 {
        let j = CGFloat(i)
        let u = (t * (0.5 + j * 0.02) + j * 0.617).truncatingRemainder(dividingBy: 1)
        let x = (j * 87 + u * 154).truncatingRemainder(dividingBy: w)
        let y = 37 - 49 * u
        for n in 0..<20 {
          let k = CGFloat(n)
          dot(x - k * 1.6, y + k * 0.51, 1 - k * 0.04, accent, 1 - k / 20, 0.72)
        }
        dot(x, y, 1.2, 0xffffff)
      }
    case .rain:
      for i in 0..<density * 22 {
        let j = CGFloat(i)
        let x = (j * 83.5).truncatingRemainder(dividingBy: w)
        let y = 30 - (j * 4.1 + t * (18 + CGFloat(i % 7) * 4)).truncatingRemainder(dividingBy: 46)
        for n in 0..<6 {
          ctx.setFillColor(ink(accent, 1 - Double(n) / 6).cgColor)
          ctx.fill(CGRect(x: x, y: y + CGFloat(n * 3), width: 2, height: 2))
        }
      }
    case .orbit:
      for n in 0..<(density + 2) {
        let j = CGFloat(n)
        let x = (j + 0.5) * w / CGFloat(density + 2)
        let radius = w / CGFloat(density + 2) * 0.44
        let path = NSBezierPath(ovalIn: NSMakeRect(x - radius, 6, radius * 2, 18))
        ink(accent, 0.5).setStroke()
        path.lineWidth = 0.6
        path.stroke()
        dot(x, 15, 11, accent, 0.14)
        dot(x, 15, 6, accent)
        dot(x + 2, 14, 4, sky, 0.7)
        let angle = t * (1.2 + j * 0.24) + j
        dot(x + cos(angle) * radius, 15 + 9 * sin(angle), 2.6, 0xffdf9a)
      }
    case .pulse:
      let pitch = CGFloat(12 - density)
      for x in stride(from: pitch / 2, to: w, by: pitch) {
        let y = 2 + abs(8 * sin(x * 0.037 + t * 2) + 4 * cos(x * 0.16 - t * 4))
        ink(accent, 0.5 + y / 29).setFill()
        NSBezierPath(
          roundedRect: NSMakeRect(x - pitch * 0.32, 15 - y, pitch * 0.64, 2 * y), xRadius: 2,
          yRadius: 2
        ).fill()
      }
    case .dragon, .phoenix, .whale, .jellyfish: break
    }
    targetRipple()
  }
  /// Expanding ring where a tap landed. Dragons breathe fire instead.
  func targetRipple() {
    guard scene != .dragon, let x = aim else { return }
    let u = min(1, (time - began) / 1.2)
    ink(accent, 1 - u).setStroke()
    let ripple = NSBezierPath(ovalIn: NSMakeRect(x - 95 * u, 15 - 14 * u, 190 * u, 28 * u))
    ripple.lineWidth = 2
    ripple.stroke()
  }
}
