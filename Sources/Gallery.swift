import AppKit

private let mint = ink(0x78f4d5)
private let muted = ink(0xb8bbcc)

/// Only the six visible cards own images. Decode the scene once into a small bitmap.
final class ThemeCard: NSButton {
  var selected = false { didSet { needsDisplay = true } }
  let theme: Theme
  private let art: NSImage
  init(_ theme: Theme, index: Int) {
    self.theme = theme
    let size = NSSize(width: 232, height: 34)
    art = NSImage(size: size)
    super.init(frame: .zero)
    title = ""
    isBordered = false
    tag = index
    setAccessibilityLabel("Preview " + theme.name)
    if let url = Bundle.main.url(forResource: String(index), withExtension: "png"),
      let image = NSImage(contentsOf: url)
    {
      art.lockFocus()
      let cropWidth = image.size.height * size.width / size.height
      var left = image.size.width * 0.18
      if theme.scene.isAnimal {
        // Center the 24 fps poster frame (frame 40) on the creature and its badge.
        let flightX = 656 * (0.47 - 0.34 * CGFloat(cos((40.0 / 24.0) * theme.speed * 0.48)))
        let center = flightX * image.size.width / 1004
        switch theme.scene {
        case .dragon: left = center - 132
        case .phoenix: left = center - 121
        case .whale: left = center - 139
        case .jellyfish: left = center - 77
        default: break
        }
      }
      left = max(0, min(image.size.width - cropWidth, left))
      let source = NSMakeRect(left, 0, cropWidth, image.size.height)
      image.draw(in: NSRect(origin: .zero, size: size), from: source, operation: .copy, fraction: 1)
      art.unlockFocus()
    }
  }
  required init?(coder: NSCoder) { fatalError() }
  override func draw(_ dirtyRect: NSRect) {
    let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 12, yRadius: 12)
    ink(isHighlighted ? 0x34364c : selected ? 0x183534 : 0x20202e).setFill()
    path.fill()
    (selected ? mint : ink(0x303042)).setStroke()
    path.lineWidth = selected ? 1.4 : 1
    path.stroke()
    let label = NSAttributedString(
      string: theme.name,
      attributes: [
        .font: NSFont.systemFont(ofSize: 14, weight: .semibold), .foregroundColor: NSColor.white,
      ])
    label.draw(at: pt(13, 11))
    let caption =
      theme.scene.rawValue.capitalized + "    ·    " + String(format: "%.2g×", theme.speed)
    NSAttributedString(
      string: caption,
      attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: selected ? mint : muted]
    ).draw(at: pt(13, 81))
    let box = NSMakeRect(13, 37, 232, 35)
    NSBezierPath(roundedRect: box, xRadius: 5, yRadius: 5).addClip()
    art.draw(in: box, from: .zero, operation: .copy, fraction: 1, respectFlipped: true, hints: nil)
  }
}

final class GalleryWindow: NSWindowController, NSWindowDelegate, NSSearchFieldDelegate {
  let draft: Draft
  let library = NSView(), panel = NSView(), preview = NSView()
  let query = NSSearchField(), selection = NSTextField(labelWithString: ""),
    message = NSTextField(labelWithString: "")
  let pageInfo = NSTextField(labelWithString: "")
  let category = NSPopUpButton(), tabs = NSSegmentedControl()
  let favorite = NSButton(), back = NSButton(), next = NSButton()
  let flight = Flight(), controls = Controls()
  var tiles = [Tile]()
  var timer: Timer?
  var timerRate: Double = 12
  var page = 0
  var slot = 0
  var onClose: (() -> Void)?
  var valid = true
  let categories: [String]
  var cards = [ThemeCard]()
  var inspectors = [String: NSControl]()
  let content = NSView()
  var presets = NSPopUpButton()
  let settingsURL: URL
  init(file: URL = Studio.file, draft: Draft = Draft()) {
    self.draft = draft
    settingsURL = file
    var seen = Set<String>()
    categories = ["All"] + draft.themes.map(\.category).filter { seen.insert($0).inserted }
    let window = NSWindow(
      contentRect: NSMakeRect(0, 0, 960, 624), styleMask: [.titled, .closable, .miniaturizable],
      backing: .buffered, defer: false)
    super.init(window: window)
    window.title = "Customize GlowKeys"
    window.delegate = self
    window.appearance = NSAppearance(named: .darkAqua)
    window.backgroundColor = ink(0x11111b)
    window.contentView = content
    window.center()
    if let data = try? Data(contentsOf: file) { draft.load(data) }
    label("GlowKeys", content, 22, 576, 129, 23, .bold)
    selection.font = .systemFont(ofSize: 14, weight: .medium)
    selection.textColor = mint
    put(selection, content, 155, 583, 264, 21)
    put(presets, content, 448, 577, 159, 30)
    refreshPresets()
    button("Save layout…", content, 611, 577, 120, #selector(saveLayout))
    button("Advanced…", content, 742, 577, 105, #selector(advanced))
    button("Revert", content, 853, 577, 85, #selector(revert))
    put(preview, content, 22, 530, 916, 30)
    preview.bounds = NSMakeRect(0, 0, 1004, 30)
    preview.wantsLayer = true
    preview.layer?.backgroundColor = NSColor.black.cgColor
    preview.layer?.cornerRadius = 7
    flight.clipsToBounds = true
    controls.frame.origin = pt(660, 0)
    for b in controls.buttons {
      b.target = self
      b.action = #selector(previewHelp)
    }
    preview.addSubview(flight)
    preview.addSubview(controls)
    put(query, content, 22, 476, 252, 31)
    query.placeholderString = "Search \(draft.themes.count) themes or animations"
    query.delegate = self
    category.addItems(withTitles: categories)
    category.setAccessibilityLabel("Category")
    bind(category, #selector(filterChanged))
    put(category, content, 282, 476, 156, 30)
    favorite.title = "♥  Favorites"
    favorite.setButtonType(.toggle)
    favorite.bezelStyle = .rounded
    bind(favorite, #selector(filterChanged))
    put(favorite, content, 446, 477, 104, 30)
    put(library, content, 22, 84, 532, 345)
    for (b, title, x) in [(back, "Previous", 22), (next, "Next", 467)] {
      b.title = title
      b.bezelStyle = .rounded
      bind(b, #selector(changePage(_:)))
      put(b, content, CGFloat(x), 51, 87, 29)
    }
    put(pageInfo, content, 117, 57, 345, 18)
    pageInfo.alignment = .center
    pageInfo.textColor = muted
    segments(tabs, ["Scene", "Style", "Widgets"], content, 582, 476, 356, #selector(showPanel))
    put(panel, content, 582, 58, 356, 404)
    panel.wantsLayer = true
    panel.layer?.backgroundColor = ink(0x20202e).cgColor
    panel.layer?.cornerRadius = 12
    button("Defaults", content, 19, 11, 96, #selector(defaults))
    put(message, content, 127, 15, 630, 20)
    message.font = .systemFont(ofSize: 12)
    message.textColor = muted
    let apply = button("Save and apply", content, 794, 9, 147, #selector(save))
    apply.keyEquivalent = "\r"
    refresh()
    if !draft.message.isEmpty { message.stringValue = draft.message }
    flight.paused = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    scheduleTimer(rate: 12)
  }
  required init?(coder: NSCoder) { fatalError() }
  func scheduleTimer(rate: Double) {
    timer?.invalidate()
    timerRate = rate
    timer = Timer.scheduledTimer(withTimeInterval: 1 / rate, repeats: true) { [weak self] timer in
      guard let self else {
        timer.invalidate()
        return
      }
      guard self.window?.occlusionState.contains(.visible) == true else { return }
      self.flight.step()
      self.tiles.forEach { $0.update(self.flight.time) }
    }
  }
  func windowWillClose(_ notification: Notification) {
    timer?.invalidate()
    timer = nil
    onClose?()
  }
  func put(_ view: NSView, _ parent: NSView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat)
  {
    view.frame = NSMakeRect(x, y, w, h)
    parent.addSubview(view)
  }
  func bind(_ control: NSControl, _ selector: Selector) {
    control.target = self
    control.action = selector
  }
  @discardableResult func label(
    _ text: String, _ parent: NSView, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat,
    _ size: CGFloat = 13, _ weight: NSFont.Weight = .regular
  ) -> NSTextField {
    let l = NSTextField(labelWithString: text)
    l.font = .systemFont(ofSize: size, weight: weight)
    put(l, parent, x, y, width, ceil(size * 1.4))
    return l
  }
  @discardableResult func button(
    _ title: String, _ parent: NSView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ action: Selector
  ) -> NSButton {
    let b = NSButton(title: title, target: self, action: action)
    put(b, parent, x, y, w, 30)
    return b
  }
  func segments(
    _ c: NSSegmentedControl, _ titles: [String], _ parent: NSView, _ x: CGFloat, _ y: CGFloat,
    _ width: CGFloat, _ selector: Selector
  ) {
    c.segmentCount = titles.count
    for (i, title) in titles.enumerated() { c.setLabel(title, forSegment: i) }
    c.segmentDistribution = .fillEqually
    c.selectedSegment = 0
    bind(c, selector)
    put(c, parent, x, y, width, 30)
  }
  func refresh() {
    slot = min(slot, max(0, draft.widgets.count - 1))
    renderCards()
    showPanel()
    updatePreview()
  }
  func reload(_ data: Data) {
    draft.message = ""
    draft.load(data)
    refresh()
  }
  func updatePreview() {
    do {
      let settings = try Settings.decode(draft.data)
      tiles.forEach { $0.removeFromSuperview() }
      tiles = layoutStrip(preview, flight, controls, settings)
      let rate = settings.fps >= 24 ? 24.0 : 12.0
      if rate != timerRate { scheduleTimer(rate: rate) }
      selection.stringValue = draft.selection
      valid = true
      message.textColor = muted
      message.stringValue = "Preview only. Save and apply to change your Touch Bar."
    } catch {
      valid = false
      message.textColor = .systemOrange
      message.stringValue = error.localizedDescription
    }
  }
  @objc func previewHelp() {
    message.stringValue =
      "Adjust buttons in Style. Preview buttons leave your Mac’s settings unchanged."
  }
  @objc func filterChanged() {
    draft.category = category.titleOfSelectedItem ?? "All"
    draft.query = query.stringValue.trimmingCharacters(in: .whitespaces)
    draft.favoritesOnly = favorite.state == .on
    page = 0
    renderCards()
  }
  @objc func clearFilters() {
    category.selectItem(at: 0)
    query.stringValue = ""
    favorite.state = .off
    filterChanged()
  }
  @objc func changePage(_ sender: NSButton) {
    page += sender === back ? -1 : 1
    renderCards()
  }
  func renderCards() {
    library.subviews.forEach { $0.removeFromSuperview() }
    cards.removeAll()
    let results = draft.matches
    let pages = max(1, (results.count + 5) / 6)
    page = min(max(0, page), pages - 1)
    back.isEnabled = page > 0
    next.isEnabled = page + 1 < pages
    pageInfo.stringValue =
      "\(results.count) \(results.count==1 ? "theme":"themes")    ·    Page \(page+1) of \(pages)"
    if results.isEmpty {
      label("No matching themes", library, 0, 198, 532, 17, .semibold).alignment = .center
      button("Clear filters", library, 193, 149, 146, #selector(clearFilters))
    }
    for (i, index) in results.dropFirst(page * 6).prefix(6).enumerated() {
      let theme = draft.themes[index]
      let x = CGFloat((i % 2) * 272)
      let y = CGFloat(233 - (i / 2) * 115)
      let card = ThemeCard(theme, index: index)
      card.selected = draft.selection == theme.name
      bind(card, #selector(selectTheme(_:)))
      put(card, library, x, y, 258, 107)
      cards.append(card)
      let liked = draft.favorites.contains(theme.name)
      let heart = button(liked ? "♥" : "♡", library, x + 218, y + 72, 32, #selector(like(_:)))
      heart.isBordered = false
      heart.tag = index
      heart.contentTintColor = liked ? .systemPink : muted
      heart.font = .systemFont(ofSize: 20)
      heart.setAccessibilityLabel((liked ? "Unfavorite " : "Favorite ") + theme.name)
    }
  }
  @objc func like(_ button: NSButton) {
    draft.toggleFavorite(draft.themes[button.tag].name)
    renderCards()
  }
  @objc func selectTheme(_ card: ThemeCard) {
    draft.choose(card.theme)
    cards.forEach { $0.selected = $0 === card }
    showPanel()
    updatePreview()
  }
  @objc func save() {
    draft.save(to: settingsURL)
    message.stringValue = draft.message
  }
  @objc func revert() { reload((try? Data(contentsOf: settingsURL)) ?? Data("{}".utf8)) }
  @objc func defaults() { reload(Data("{}".utf8)) }
  @objc func advanced() { draft.advanced?(String(decoding: draft.data, as: UTF8.self)) }
  func controlTextDidChange(_ obj: Notification) {
    guard let field = obj.object as? NSTextField else { return }
    if field === query { filterChanged() } else { edit(field) }
  }
}
