import AppKit

typealias P = NSPoint
func ink(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
  NSColor(
    srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat(hex >> 8 & 255) / 255,
    blue: CGFloat(hex & 255) / 255, alpha: alpha)
}
func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ c: Int, _ a: CGFloat = 1, _ scale: CGFloat = 1)
{
  let ctx = NSGraphicsContext.current!.cgContext
  ctx.setFillColor(
    red: CGFloat(c >> 16) / 255, green: CGFloat(c >> 8 & 255) / 255, blue: CGFloat(c & 255) / 255,
    alpha: a)
  ctx.fillEllipse(in: NSMakeRect(x - r, y - r * scale, 2 * r, 2 * r * scale))
}
func poly(_ c: Int, _ pts: [P], _ a: CGFloat = 1) {
  let ctx = NSGraphicsContext.current!.cgContext
  ctx.setFillColor(
    red: CGFloat(c >> 16) / 255, green: CGFloat(c >> 8 & 255) / 255, blue: CGFloat(c & 255) / 255,
    alpha: a)
  ctx.addLines(between: pts)
  ctx.closePath()
  ctx.fillPath()
}
func pt(_ x: CGFloat, _ y: CGFloat) -> P { P(x: x, y: y) }
final class Flight: NSView {
  var time: CGFloat = 0
  var aim: CGFloat?
  var began: CGFloat = -10
  var launch: CGFloat = 0
  var paused = false
  var speed = 1.0
  var scene = Scene.dragon
  var accent = 0x69f2de, density = 3
  var badge = "KING"
  var stars = true
  var bodyTint: Int?, wingTint: Int?, flameTint: Int?
  var planets = true, aliens = true
  var sky = 0x351455 { didSet { if sky != oldValue { background = nil } } }
  private var background: NSGradient?
  var last = ProcessInfo.processInfo.systemUptime
  override var intrinsicContentSize: NSSize { NSSize(width: 610, height: 30) }
  override var acceptsFirstResponder: Bool { true }
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  func cruise() -> CGFloat { bounds.width * (0.47 - 0.34 * cos(time * 0.48)) }
  func position() -> CGFloat {
    guard let a = aim else { return cruise() }
    let t = time - began
    let k = min(1, max(0, (t - 1.2) / 0.7))
    let dest = max(48, min(bounds.width - 48, a + (a > launch ? -85 : 85)))
    let v = launch + (dest - launch) * min(1, t * 3)
    return v + (cruise() - v) * k
  }
  func fire(_ x: CGFloat) {
    launch = position()
    aim = x
    began = time
    paused = false
    needsDisplay = true
  }
  var kingUntil: CGFloat = -1
  var crowned: Bool { time < kingUntil }
  func tap(_ x: CGFloat) {
    if scene.isAnimal && abs(x - position()) <= CGFloat(scene.hitRadius) {
      kingUntil = time + 2
      needsDisplay = true
      if paused {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
          guard let self, self.paused else { return }
          self.kingUntil = -1
          self.needsDisplay = true
        }
      }
    } else {
      fire(x)
    }
  }
  override func mouseDown(with event: NSEvent) {
    tap(convert(event.locationInWindow, from: nil).x)
  }
  override func mouseDragged(with event: NSEvent) {
    if aim != nil { aim = convert(event.locationInWindow, from: nil).x }
  }
  func step() {
    let now = ProcessInfo.processInfo.systemUptime
    defer { last = now }
    guard !paused else { return }
    time += min(0.1, now - last) * speed
    if time - began > 1.9 { aim = nil }
    needsDisplay = true
  }
  override func draw(_ rect: NSRect) {
    guard bounds.height > 0 else { return }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSBezierPath(rect: bounds).addClip()
    let transform = NSAffineTransform()
    transform.scaleX(by: 1, yBy: bounds.height / 30)
    transform.concat()
    let w = bounds.width
    let t = time
    func wrap(_ n: CGFloat) -> CGFloat {
      let l = w + 50
      return n - floor(n / l) * l - 25
    }
    if background == nil {
      background = NSGradient(colors: [ink(sky), ink(0x110d31), ink(0x040617)])
    }
    background?.draw(
      in: NSMakeRect(0, 0, w, 30), angle: 90)
    for i in 0..<(stars ? density * 35 : 0) {
      let j = CGFloat(i)
      let x = wrap(j * 137.83 - t * CGFloat(3 + i % 4))
      let y = CGFloat((i * 37) % 27) + 2
      dot(x, y, i % 8 == 0 ? 0.8 : 0.4, 0xbcfaff, 0.65 + 0.34 * sin(j + t * 2))
      if i % 16 == 0 {
        dot(x, y, 1.9, 0x88ddff, 0.85, 0.14)
        dot(x, y, 0.28, 0xffffff, 1, 6)
      }
    }
    if !scene.isAnimal {
      landscape(w, t)
      return
    }
    if scene != .dragon {
      drawCreature(w, t)
      return
    }
    for i in 0..<(planets ? 3 : 0) {
      let x = wrap(85 + CGFloat(i) * 216 - t * 2)
      let y: CGFloat = i == 1 ? 14 : 19
      let c = [0xff62b3, 0x836aff, 0x27dcff][i]
      dot(x, y, 12, c, 0.12)
      dot(x, y, 8, c)
      dot(x + 2, y - 1, 6.8, 0x34195f, 0.75)
      poly(0xffc3fc, [pt(x - 15, y - 5), pt(x + 13, y + 6), pt(x + 8, y + 2), pt(x - 10, y - 5)])
    }
    for i in 0..<45 {
      let x = wrap(CGFloat(i) * 15.5 - t * 12)
      let h = CGFloat(3 + i * 7 % 6)
      poly(0x6634ac, [pt(x - 10, 0), pt(x, h), pt(x + 9, 0)])
      poly(0x241346, [pt(x - 7, 0), pt(x, h), pt(x + 11, 0)])
    }
    for i in 0..<(aliens ? 3 : 0) {
      let x = wrap(190 + CGFloat(i) * 203 - t * 25)
      let y = 14 + 5 * sin(t * 2 + CGFloat(i) * 5)
      dot(x, y, 6, 0x64ffd0, 1, 0.87)
      for d: CGFloat in [-2, 2] { dot(x + d, y + 1, 1.15, 0x102336, 1, 1.5) }
      dot(x, y - 3, 11, 0xd981ff, 1, 0.26)
      dot(x, y - 4, 9, 0x592acd, 1, 0.27)
      for d: CGFloat in [-6, 0, 6] { dot(x + d, y - 4, 0.86, 0xfffa97) }
    }
    let x = position()
    let forward = aim.map { $0 >= launch } ?? (sin(t * 0.48) >= 0)
    let dir: CGFloat = forward ? 1 : -1
    if crowned {
      let left = max(1, min(w - 48, dir > 0 ? x - 87 : x + 40))
      let box = NSBezierPath(roundedRect: NSMakeRect(left, 10, 46, 16), xRadius: 5, yRadius: 5)
      ink(0x201234).setFill()
      box.fill()
      ink(0xffcd54).setStroke()
      box.lineWidth = 0.85
      box.stroke()
      poly(
        0xffcb45,
        [
          pt(left + 4, 21), pt(left + 7, 18), pt(left + 9, 22), pt(left + 11, 18),
          pt(left + 14, 21), pt(left + 13, 15), pt(left + 5, 15),
        ])
      let label = NSAttributedString(
        string: badge,
        attributes: [
          .font: NSFont.systemFont(ofSize: 10, weight: .heavy), .foregroundColor: ink(0xffdf7c),
        ])
      NSGraphicsContext.saveGraphicsState()
      let fit = NSAffineTransform()
      fit.translateX(by: left + 16, yBy: 18 - label.size().height / 2)
      fit.scaleX(by: min(1, 28 / max(1, label.size().width)), yBy: 1)
      fit.concat()
      label.draw(at: .zero)
      NSGraphicsContext.restoreGraphicsState()
    }
    let tr = NSAffineTransform()
    tr.translateX(by: x, yBy: 13 + 1.5 * sin(t * 3))
    tr.scaleX(by: dir, yBy: 1)
    tr.concat()
    let burst = aim != nil
    let power = burst ? 1 : max(0, min(1, 0.5 + 1.4 * cos(t * 2.7)))
    if power > 0 {
      let reach = burst ? max(24, abs((aim ?? x) - x) - 22) : 56 * power
      for i in 0..<65 {
        let j = CGFloat(i)
        let u = (j / 65 + t * 1.7).truncatingRemainder(dividingBy: 1)
        let fx = 22 + u * reach
        let fy = 1 + sin(j * 41 + t * 7) * u * 8 + u * u * 3
        let r = (1 - u) * 4.6 + 0.5
        dot(fx, fy, r * 2, flameTint ?? 0xff3912, 0.15, 0.9)
        dot(fx, fy, r, i % 3 == 0 ? 0xffb000 : flameTint ?? 0xff4615, 0.95, 0.76)
      }
      for i in 0..<27 {
        let u = CGFloat(i) / 27
        dot(
          22 + reach * u * 0.76, 1 + sin(u * 16 - t * 14) * u * 3, 3 * (1 - u),
          i < 13 ? 0xfffbc2 : flameTint ?? 0xffda28, 1, 0.75)
      }
    }
    let flap = sin(t * 8)
    let wing = 9 + 6 * flap
    poly(wingTint ?? 0x8757ff, [pt(-4, 1), pt(5, wing), pt(15, wing + 1), pt(9, 4), pt(8, 0)])
    for i in (0...32).reversed() {
      let u = CGFloat(i) / 32
      let y = sin(u * 6 - t * 5) * u * 5
      dot(-10 - u * 32, y, 4 - 3.5 * u, bodyTint ?? 0x29e4d6)
      if i % 5 == 0 {
        poly(
          0xed79ff,
          [pt(-12 - u * 32, y + 2), pt(-10 - u * 32, y + 6 - 3 * u), pt(-8 - u * 32, y + 2)])
      }
    }
    for dx: CGFloat in [-9, 4] {
      poly(0x14b5c2, [pt(dx - 3, -1), pt(dx + 3, -3), pt(dx, -8), pt(dx + 3, -9), pt(dx - 5, -9)])
    }
    dot(0, 0, 14, bodyTint ?? 0x37f5cd, 1, 0.42)
    dot(1, -2, 11, 0xffda85, 1, 0.29)
    poly(
      bodyTint ?? 0x2dfed8,
      [
        pt(4, 2), pt(12, 10), pt(19, 8), pt(24, 5), pt(24, 3), pt(16, 2), pt(23, 0), pt(21, -2),
        pt(10, -2),
      ])
    poly(0xffcd72, [pt(12, 7), pt(6, 14), pt(17, 8)])
    dot(16, 6, 2.1, 0x171328)
    dot(16.5, 6, 1, 0xfffc75)
    dot(22, 5, 0.65, 0x15172b)
    let a = pt(-2, 1)
    let b = pt(-12, wing)
    let c = pt(-29, wing - 1)
    poly(0xff76f6, [a, b, c, pt(-23, wing - 6), pt(-21, 1), pt(-15, 4), pt(-10, 0)])
    poly(
      wingTint ?? 0x923ffe,
      [a, pt(-12, wing - 1), pt(-25, wing - 2), pt(-20, 3), pt(-15, 5), pt(-10, 1)])
    poly(bodyTint ?? 0x51f8ed, [a, b, c, pt(-12, wing - 2)])
  }
}
func layoutStrip(_ strip: NSView, _ flight: Flight, _ controls: Controls, _ settings: Settings)
  -> [Tile]
{
  let width = CGFloat(656 - 80 * settings.widgets.count)
  flight.frame = NSMakeRect(0, 0, width, 30)
  flight.setScene(settings)
  for (i, b) in controls.buttons.enumerated() {
    b.style = settings.style
    b.radius = settings.radius
    b.tint = settings.accent ?? Controls.palette[i]
    b.needsDisplay = true
  }
  return settings.widgets.enumerated().map { index, widget in
    let tile = Tile(
      widget, clock12: settings.clock12, accent: settings.accent, x: width + 4 + CGFloat(index * 80)
    )
    strip.addSubview(tile)
    return tile
  }
}

class App: NSObject, NSApplicationDelegate {
  var installed = false
  let bar = NSTouchBar()
  let tray = NSCustomTouchBarItem(identifier: .init("local.glowkeys.tray"))
  let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
  let flight = Flight()
  let controls = Controls()
  let strip = NSView(frame: NSMakeRect(0, 0, 1004, 30))
  var tiles = [Tile]()
  private var activeStudio: Studio?
  var studio: Studio {
    if let activeStudio { return activeStudio }
    let editor = Studio()
    editor.onClose = { [weak self] in self?.activeStudio = nil }
    activeStudio = editor
    return editor
  }
  private var activeGallery: GalleryWindow?
  private var timer: Timer?
  private var idleTimer: Timer?
  private var idleRefresh = IdleRefresh()
  private let awakeKey = "KeepTouchBarAwake"
  private let awakeItem = NSMenuItem(title: "Keep Touch Bar awake", action: nil, keyEquivalent: "")
  private var fps = 16
  func configure(_ settings: Settings) {
    tiles.forEach { $0.removeFromSuperview() }
    tiles = layoutStrip(strip, flight, controls, settings)
    if fps != settings.fps {
      fps = settings.fps
      if installed { startTimer() }
    }
  }
  @objc func customize() {
    if let window = activeGallery {
      window.showWindow(nil)
    } else {
      let window = GalleryWindow()
      activeGallery = window
      window.onClose = { [weak self] in self?.activeGallery = nil }
      window.draft.apply = { [weak self] settings in
        self?.configure(settings)
        self?.show()
      }
      window.draft.advanced = { [weak self] json in self?.advanced(json) }
      window.showWindow(nil)
    }
    NSApp.activate(ignoringOtherApps: true)
  }
  func advanced(_ json: String) {
    let panel = studio
    if panel.window?.isVisible != true {
      panel.editor.string = json
      panel.feedback.stringValue = ""
    }
    panel.apply = { [weak self, weak panel] settings in
      guard let self, let panel else { return }
      self.activeGallery?.reload(Data(panel.editor.string.utf8))
      self.configure(settings)
      self.show()
    }
    panel.showWindow(nil)
    NSApp.activate(ignoringOtherApps: true)
    panel.window?.makeFirstResponder(panel.editor)
  }
  func startTimer() {
    timer?.invalidate()
    let tick = Timer(timeInterval: 1 / Double(fps), repeats: true) { [weak self] _ in
      guard let self, self.bar.isVisible, CGDisplayIsAsleep(CGMainDisplayID()) == 0 else { return }
      self.flight.step()
      self.tiles.forEach { $0.update(self.flight.time) }
    }
    tick.tolerance = 0.005
    timer = tick
    RunLoop.main.add(tick, forMode: .common)
  }
  func applicationDidFinishLaunching(_ note: Notification) {
    status.button?.title = "🐉"
    let menu = NSMenu()
    for (title, action) in [
      ("Customize…", #selector(customize)), ("Show Touch Bar", #selector(show)),
      ("Trigger animation", #selector(fire)),
      ("Pause or resume", #selector(pause)), ("Show Apple controls", #selector(hide)),
      ("Quit GlowKeys", #selector(quit)),
    ] {
      menu.addItem(withTitle: title, action: action, keyEquivalent: "").target = self
    }
    awakeItem.target = self
    awakeItem.action = #selector(toggleAwake)
    awakeItem.state = UserDefaults.standard.bool(forKey: awakeKey) ? .on : .off
    awakeItem.toolTip = "Requires keyboard backlight timeout set to Never. Uses more battery."
    menu.insertItem(awakeItem, at: 2)
    status.menu = menu
    let mainMenu = NSMenu()
    let edit = NSMenu(title: "Edit")
    for (name, key, action) in [
      ("Cut", "x", #selector(NSText.cut(_:))), ("Copy", "c", #selector(NSText.copy(_:))),
      ("Paste", "v", #selector(NSText.paste(_:))),
      ("Select all", "a", #selector(NSText.selectAll(_:))),
    ] {
      edit.addItem(withTitle: name, action: action, keyEquivalent: key)
    }
    let editItem = NSMenuItem()
    editItem.submenu = edit
    mainMenu.addItem(editItem)
    NSApp.mainMenu = mainMenu
    let item = NSCustomTouchBarItem(identifier: .init("local.glowkeys.flight"))
    flight.setAccessibilityLabel("Flying dragon. Tap to breathe fire.")
    strip.widthAnchor.constraint(equalToConstant: 1004).isActive = true
    strip.heightAnchor.constraint(equalToConstant: 30).isActive = true
    flight.frame = NSMakeRect(0, 0, 656, 30)
    controls.frame.origin = pt(660, 0)
    controls.restore = { [weak self] in self?.hide() }
    flight.clipsToBounds = true
    strip.addSubview(flight)
    strip.addSubview(controls)
    item.view = strip
    bar.templateItems = [item]
    bar.defaultItemIdentifiers = [item.identifier]
    tray.view = NSButton(title: "🐉", target: self, action: #selector(show))
    if CommandLine.arguments.contains("--check") {
      let example = try! Settings.decode(
        Data(contentsOf: Bundle.main.url(forResource: "Example", withExtension: "json")!))
      checkEditor()
      let draft = Draft()
      for theme in draft.themes {
        draft.choose(theme)
        let settings = try! Settings.decode(draft.data)
        configure(settings)
        precondition(
          flight.scene == theme.scene
            && controls.buttons[0].tint == (settings.accent ?? Controls.palette[0]))
      }
      draft.widgets = [["kind": "clock"], ["kind": "counter"]]
      draft.choose(draft.themes[0])
      precondition(draft.widgets.count == 2)
      let temp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
      draft.save(to: temp)
      let saved = try! Data(contentsOf: temp)
      draft.values["speed"] = 99
      draft.save(to: temp)
      let protected = try! Data(contentsOf: temp)
      precondition(saved == protected)
      try! FileManager.default.removeItem(at: temp)
      print("PASS theme selection, widget preservation, atomic save and invalid input")
      studio.example()
      precondition(studio.editor.string.contains("frames"))
      studio.editor.string = "{"
      studio.save()
      precondition(studio.feedback.stringValue.contains("JSON"))
      studio.defaults()
      precondition(studio.editor.string == "{}")
      configure(example)
      precondition(tiles.count == 3 && tiles.last!.frame.maxX <= controls.frame.minX)
      tiles[1].performClick(nil)
      precondition(tiles[1].title == "XP 1")
      tiles[0].performClick(nil)
      tiles[0].update(0.4)
      precondition(tiles[0].title == example.widgets[0].frames[0])
      configure(try! Settings.decode(Data("{}".utf8)))
      precondition(
        tiles.isEmpty && flight.frame.width == 656
          && controls.buttons[0].tint == Controls.palette[0])
      print("PASS example layout, counter, freeze, reset")
      precondition(bar.item(forIdentifier: item.identifier)?.view === strip)
      controls.hit(controls.buttons[0])
      precondition(controls.expanded)
      controls.hit(controls.buttons[0])
      flight.frame = NSMakeRect(0, 0, 610, 30)
      flight.tap(flight.position())
      precondition(flight.crowned && flight.aim == nil)
      flight.time = 2.1
      precondition(!flight.crowned)
      flight.time = 0
      flight.tap(480)
      flight.time = 0.5
      precondition(flight.position() == 395)
      flight.fire(60)
      flight.time = 1
      precondition(flight.position() == 145)
      flight.time = 4
      flight.step()
      precondition(flight.aim == nil)
      print("PASS KING tap and expiry, flight, fire left and right, return to cruise")
      for animal in [Scene.phoenix, .whale, .jellyfish] {
        configure(try! Settings.decode(Data("{\"scene\":\"\(animal.rawValue)\"}".utf8)))
        flight.frame = NSMakeRect(0, 0, 610, 30)
        flight.time = 0
        flight.tap(flight.position() + CGFloat(animal.hitRadius) - 1)
        precondition(flight.crowned && flight.aim == nil, animal.rawValue)
        flight.time = 2.1
        precondition(!flight.crowned)
        flight.time = 0
        flight.tap(480)
        flight.time = 0.5
        precondition(flight.position() == 395, animal.rawValue)
      }
      print("PASS tap-to-crown and tap-to-lure for phoenix, whale and jellyfish")
      exit(0)
    }
    #if DEMO
      renderDemo()
      exit(0)
    #else
      if let data = try? Data(contentsOf: Studio.file), let settings = try? Settings.decode(data) {
        configure(settings)
      }
      if CommandLine.arguments.contains("--gallery-only") {
        customize()
        return
      }
      guard installTray(tray) else {
        status.button?.title = "⚠️"
        return
      }
      installed = true
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        self.show()
        if CommandLine.arguments.contains("--preview-king") {
          self.flight.tap(self.flight.position())
        }
      }
      flight.paused = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
      startTimer()
    #endif
  }
  @objc func fire() {
    show()
    flight.fire(flight.position() < flight.bounds.midX ? flight.bounds.width - 55 : 55)
  }
  @objc func pause() { flight.paused.toggle() }
  @objc func toggleAwake() {
    awakeItem.state = awakeItem.state == .on ? .off : .on
    UserDefaults.standard.set(awakeItem.state == .on, forKey: awakeKey)
    updateIdleTimer()
  }

  private func updateIdleTimer() {
    idleTimer?.invalidate()
    idleTimer = nil
    guard installed, awakeItem.state == .on else { return }
    let timer = Timer(timeInterval: 5, repeats: true) { [weak self] _ in self?.checkIdle() }
    timer.tolerance = 0.5
    idleTimer = timer
    RunLoop.main.add(timer, forMode: .common)
  }

  private static var builtInDisplayAwake: Bool {
    NSScreen.screens.contains { screen in
      guard let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")]
        as? CGDirectDisplayID else { return false }
      return CGDisplayIsBuiltin(id) != 0 && CGDisplayIsAsleep(id) == 0
    }
  }

  private static var sessionUnlocked: Bool {
    guard let session = CGSessionCopyCurrentDictionary() as? [String: Any] else { return false }
    return session["kCGSSessionOnConsoleKey"] as? Bool == true
      && session["CGSSessionScreenIsLocked"] as? Bool != true
  }

  private func checkIdle() {
    let idle = CGEventSource.secondsSinceLastEventType(
      .combinedSessionState, eventType: CGEventType(rawValue: UInt32.max)!)
    guard idleRefresh.isDue(now: ProcessInfo.processInfo.systemUptime, idle: idle,
                            visible: bar.isVisible, awake: Self.builtInDisplayAwake,
                            unlocked: Self.sessionUnlocked) else { return }
    if !refreshTouchBarIdleTimer() {
      awakeItem.toolTip = "Couldn’t refresh the Touch Bar. Set the keyboard backlight timeout to Never."
    }
  }

  @objc func show() {
    guard installed else { return }
    if !bar.isVisible { showBar(bar, tray) }
    updateIdleTimer()
  }
  @objc func hide() {
    idleTimer?.invalidate()
    idleTimer = nil
    if installed { hideBar(bar) }
  }
  @objc func quit() { NSApp.terminate(nil) }
  func applicationWillTerminate(_ notification: Notification) {
    hide()
    removeTray(tray)
  }
}
let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
