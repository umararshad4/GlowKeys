import AppKit

final class Tile: NSButton {
  let widget: Settings.Widget
  var count = 0
  override func draw(_ rect: NSRect) {
    let box = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 7, yRadius: 7)
    let tint = bezelColor ?? .white
    ink(0x110d31).setFill()
    box.fill()
    tint.withAlphaComponent(isHighlighted ? 0.45 : 0.14).setFill()
    box.fill()
    tint.withAlphaComponent(0.7).setStroke()
    box.lineWidth = 0.75
    box.stroke()
    var size: CGFloat = 12
    func label() -> NSAttributedString {
      NSAttributedString(
        string: title,
        attributes: [
          .font: NSFont.monospacedDigitSystemFont(ofSize: size, weight: .bold),
          .foregroundColor: tint,
        ])
    }
    while size > 7 && label().size().width > 68 { size -= 1 }
    let text = label()
    text.draw(at: pt(bounds.midX - text.size().width / 2, bounds.midY - text.size().height / 2))
  }
  var frozen = false
  let clock12: Bool
  var shownMinute: Int?
  static let clockAM: DateFormatter = {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "h:mm a"
    return f
  }()
  static let clock: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "HH:mm"
    return f
  }()
  init(_ widget: Settings.Widget, clock12: Bool, accent: Int?, x: CGFloat) {
    self.clock12 = clock12
    self.widget = widget
    super.init(frame: NSMakeRect(x, 1, 76, 28))
    bezelStyle = .rounded
    bezelColor = ink(widget.color ?? accent ?? 0x5efce8)
    font = .monospacedDigitSystemFont(ofSize: 12, weight: .bold)
    target = self
    action = #selector(tap)
    update(0)
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc func tap() {
    switch widget.kind {
    case .counter:
      count = (count + 1) % 10000
      update(0)
    case .frames: frozen.toggle()
    case .clock: break
    }
  }
  func update(_ time: Double) {
    let text: String
    switch widget.kind {
    case .clock:
      let date = Date()
      let minute = Int(date.timeIntervalSince1970 / 60)
      guard shownMinute != minute else { return }
      shownMinute = minute
      text = (clock12 ? Self.clockAM : Self.clock).string(from: date)
    case .frames:
      guard !frozen else { return }
      text = widget.frame(at: time)
    case .counter: text = "\(widget.label) \(count)"
    }
    if title != text { title = text }
  }
}

final class Studio: NSWindowController, NSWindowDelegate {
  var onClose: (() -> Void)?
  func windowWillClose(_ notification: Notification) { onClose?() }
  let editor = NSTextView()
  let feedback = NSTextField(wrappingLabelWithString: "")
  var apply: ((Settings) -> Void)?
  static var file: URL {
    FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("GlowKeys/settings.json")
  }
  init() {
    let w = NSWindow(
      contentRect: NSMakeRect(0, 0, 640, 470), styleMask: [.titled, .closable], backing: .buffered,
      defer: false)
    super.init(window: w)
    w.delegate = self
    w.title = "Advanced settings"
    w.center()
    let hint = NSTextField(
      labelWithString: "Add up to three widgets. Try the example or use {} to restore the dragon.")
    hint.frame = NSMakeRect(20, 426, 600, 24)
    w.contentView?.addSubview(hint)
    let scroll = NSScrollView(frame: NSMakeRect(20, 92, 600, 330))
    scroll.hasVerticalScroller = true
    editor.isRichText = false
    editor.isAutomaticQuoteSubstitutionEnabled = false
    editor.isAutomaticDashSubstitutionEnabled = false
    editor.isAutomaticSpellingCorrectionEnabled = false
    editor.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
    editor.textContainerInset = NSMakeSize(10, 10)
    editor.frame = scroll.contentView.bounds
    editor.autoresizingMask = [.width]
    editor.textContainer?.widthTracksTextView = true
    scroll.documentView = editor
    w.contentView?.addSubview(scroll)
    feedback.frame = NSMakeRect(20, 50, 600, 36)
    w.contentView?.addSubview(feedback)
    for (name, x, selector) in [
      ("Load example", 18, #selector(example)), ("Defaults", 160, #selector(defaults)),
      ("Save and apply", 484, #selector(save)),
    ] {
      let b = NSButton(title: name, target: self, action: selector)
      b.frame = NSMakeRect(CGFloat(x), 14, 138, 32)
      w.contentView?.addSubview(b)
    }
    editor.string = (try? String(contentsOf: Self.file, encoding: .utf8)) ?? "{}"
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc func example() {
    guard let url = Bundle.main.url(forResource: "Example", withExtension: "json"),
      let text = try? String(contentsOf: url, encoding: .utf8)
    else { return }
    editor.string = text
    feedback.stringValue = "Save to try the example on your Touch Bar."
  }
  @objc func defaults() {
    editor.string = "{}"
    feedback.stringValue = "Save to restore the original colors and remove widgets."
  }
  @objc func save() {
    do {
      let data = Data(editor.string.utf8)
      let settings = try Settings.decode(data)
      try FileManager.default.createDirectory(
        at: Self.file.deletingLastPathComponent(), withIntermediateDirectories: true)
      try data.write(to: Self.file, options: .atomic)
      apply?(settings)
      feedback.stringValue = "Saved. Your Touch Bar is up to date."
    } catch { feedback.stringValue = error.localizedDescription }
  }
}
