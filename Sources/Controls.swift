import AppKit

func audio(_ command: String) -> String? {
  var error: NSDictionary?
  let result = NSAppleScript(source: command)?.executeAndReturnError(&error)
  return error == nil ? result?.stringValue : nil
}
final class Neon: NSButton {
  var tint = 0x58ffe0
  var radius: CGFloat = 8
  var style = ButtonLook.neon
  var icon = ""
  override var intrinsicContentSize: NSSize { NSSize(width: tag == 0 ? 36 : 77, height: 30) }
  override func draw(_ rect: NSRect) {
    let r = bounds.insetBy(dx: 2, dy: 1.5)
    let p = NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius)
    if style == .neon {
      NSGradient(colors: [ink(0x100e2c), ink(tint, isHighlighted ? 0.82 : 0.28)])!.draw(
        in: p, angle: 90)
    } else {
      ink(0x090b18).setFill()
      p.fill()
      ink(tint, isHighlighted ? 0.6 : style == .solid ? 0.33 : 0.04).setFill()
      p.fill()
    }
    ink(tint, 0.8).setStroke()
    p.lineWidth = 0.6
    p.stroke()
    let x = r.midX
    let y = r.midY
    if icon == "orb" {
      for i in 0..<20 {
        let a = CGFloat(i) * CGFloat.pi / 10
        dot(
          x + cos(a) * 6, y + sin(a) * 6, 3.2, [0x25efff, 0xc291ff, 0xff549e, 0x698aff][i / 5], 0.8)
      }
      dot(x, y, 5.5, 0x381969)
      dot(x - 1, y + 1, 3.4, 0xacfaff)
      dot(x - 2, y + 2, 1.6, 0xffffff)
      return
    }
    let cfg = NSImage.SymbolConfiguration(pointSize: 15, weight: .semibold).applying(
      .init(paletteColors: [ink(tint)]))
    if let image = NSImage(systemSymbolName: icon, accessibilityDescription: nil)?
      .withSymbolConfiguration(cfg)
    {
      image.draw(
        at: pt(x - image.size.width / 2, y - image.size.height / 2), from: .zero,
        operation: .sourceOver, fraction: 1)
    }
  }
}
final class Controls: NSView {
  static let palette = [0xb19aff, 0xffcf58, 0x43ffdb, 0xff72bb, 0x9b8fff]
  let slider = NSSlider(value: 0, minValue: 0, maxValue: 1, target: nil, action: nil)
  var buttons = [Neon]()
  var expanded = false
  var light = false
  var timeout: Timer?
  var restore: (() -> Void)?
  override var intrinsicContentSize: NSSize { NSSize(width: 344, height: 30) }
  init() {
    super.init(frame: NSMakeRect(0, 0, 344, 30))
    for i in 0..<5 {
      let b = Neon()
      b.tag = i
      b.isBordered = false
      b.frame = NSMakeRect(i == 0 ? 0 : CGFloat(36 + 77 * (i - 1)), 0, i == 0 ? 36 : 77, 30)
      b.target = self
      b.action = #selector(hit(_:))
      b.tint = Self.palette[i]
      addSubview(b)
      buttons.append(b)
    }
    slider.frame = NSMakeRect(47, 3, 286, 24)
    slider.target = self
    slider.action = #selector(adjust)
    slider.isContinuous = true
    addSubview(slider)
    reset()
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc func reset() {
    timeout?.invalidate()
    slider.isHidden = true
    let icons =
      expanded
      ? ["chevron.right", "sun.min.fill", "sun.max.fill", "minus.circle.fill", "plus.circle.fill"]
      : ["chevron.left", "sun.max.fill", "speaker.wave.2.fill", "speaker.slash.fill", "orb"]
    let labels =
      expanded
      ? ["Collapse", "Dim", "Brighten", "Quieter", "Louder"]
      : ["Expand", "Brightness", "Volume", "Mute or unmute", "Siri"]
    for (i, b) in buttons.enumerated() {
      b.icon = icons[i]
      b.setAccessibilityLabel(labels[i])
      b.isHidden = false
      b.needsDisplay = true
    }
  }
  func level() -> Double? {
    if light {
      let v = brightness()
      return v < 0 ? nil : Double(v)
    }
    return audio("return (output volume of (get volume settings)) as text").flatMap { Double($0) }
      .map { $0 / 100 }
  }
  func store(_ value: Double) {
    let v = min(1, max(0, value))
    if light {
      if !setLight(Float(v)) { restore?() }
    } else if audio("set volume output volume \(Int((v*100).rounded()))\nreturn \"ok\"") == nil {
      restore?()
    }
  }
  func schedule() {
    timeout?.invalidate()
    timeout = Timer.scheduledTimer(withTimeInterval: 4, repeats: false) { [weak self] _ in
      self?.reset()
    }
  }
  @objc func adjust() {
    store(slider.doubleValue)
    schedule()
  }
  @objc func hit(_ b: Neon) {
    let i = b.tag
    if i == 0 {
      if slider.isHidden { expanded.toggle() }
      reset()
      return
    }
    if expanded {
      light = i <= 2
      guard let v = level() else {
        restore?()
        return
      }
      store(v + (i % 2 == 0 ? 0.0625 : -0.0625))
      return
    }
    if i == 4 {
      if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Siri") {
        NSWorkspace.shared.open(url)
      } else {
        restore?()
      }
    } else if i == 3 {
      if audio(
        "set volume output muted (not (output muted of (get volume settings)))\nreturn \"ok\"")
        == nil
      {
        restore?()
      }
    } else {
      light = i == 1
      guard let v = level() else {
        restore?()
        return
      }
      slider.doubleValue = v
      slider.trackFillColor = ink(b.tint)
      slider.setAccessibilityLabel(light ? "Brightness" : "Volume")
      buttons.dropFirst().forEach { $0.isHidden = true }
      buttons[0].icon = "chevron.right"
      buttons[0].needsDisplay = true
      slider.isHidden = false
      schedule()
    }
  }
}
