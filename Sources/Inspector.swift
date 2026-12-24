import AppKit

private let fpsTitles = [
  "10 fps · Eco", "16 fps · Default", "24 fps · Smooth", "30 fps · Fluid", "60 fps · Ultra",
]

extension GalleryWindow {
  func control(_ view: NSControl, _ key: String, _ name: String, _ y: CGFloat) {
    let caption = label(name, panel, 17, y + 5, 128)
    view.identifier = NSUserInterfaceItemIdentifier(key)
    view.setAccessibilityLabel(name)
    caption.setAccessibilityElement(false)
    inspectors[key] = view
    bind(view, #selector(edit(_:)))
    put(view, panel, 144, y, 194, 28)
  }
  func menu(_ key: String, _ name: String, _ titles: [String], _ current: String, _ y: CGFloat) {
    let m = NSPopUpButton()
    m.addItems(withTitles: titles)
    m.selectItem(withTitle: current)
    control(m, key, name, y)
  }
  func range(
    _ key: String, _ name: String, _ min: Double, _ max: Double, _ value: Double, _ y: CGFloat
  ) {
    let s = NSSlider(value: value, minValue: min, maxValue: max, target: nil, action: nil)
    control(s, key, name, y)
    s.frame.size.width = 138
    let readout = label("", panel, 283, y + 6, 56, 12, .medium)
    readout.alignment = .right
    inspectors[key + "Value"] = readout
    updateRange(key, value)
  }
  func updateRange(_ key: String, _ value: Double) {
    inspectors[key + "Value"]?.stringValue = String(
      format: key == "speed" ? "%.2f×" : key == "interval" ? "%.2fs" : "%.0f", value)
  }
  func toggle(_ key: String, _ name: String, _ fallback: Bool, _ y: CGFloat) {
    let box = NSButton(checkboxWithTitle: name, target: self, action: #selector(edit(_:)))
    box.state = (draft.values[key] as? Bool ?? fallback) ? .on : .off
    box.identifier = NSUserInterfaceItemIdentifier(key)
    inspectors[key] = box
    put(box, panel, 17, y, 316, 24)
  }
  func color(_ key: String, _ name: String, _ hex: String?, _ fallback: Int, _ y: CGFloat) {
    let well = NSColorWell()
    well.color = ink((try? Settings.color(hex)) ?? fallback)
    well.colorWellStyle = .expanded
    control(well, key, name, y)
  }
  func text(_ key: String, _ name: String, _ value: String, _ y: CGFloat) {
    let field = NSTextField(string: value)
    field.delegate = self
    field.bezelStyle = .roundedBezel
    control(field, key, name, y)
  }
  @objc func showPanel() {
    inspectors.removeAll()
    panel.subviews.forEach { $0.removeFromSuperview() }
    let values = draft.values
    let scene = values["scene"] as? String ?? "dragon"
    switch tabs.selectedSegment {
    case 0:
      menu(
        "scene", "Animation", Scene.allCases.map { $0.rawValue.capitalized }, scene.capitalized, 357
      )
      range("speed", "Speed", 0.25, 3, values["speed"] as? Double ?? 1, 316)
      range("density", "Density", 1, 5, Double(values["density"] as? Int ?? 3), 278)
      menu("fps", "Frame rate", fpsTitles, fpsLabel, 237)
      toggle("stars", "Show stars", true, 201)
      if scene == "dragon" {
        text("badge", "Badge", values["badge"] as? String ?? "KING", 156)
        toggle("planets", "Ringed planets", true, 117)
        toggle("aliens", "Flying saucers", true, 86)
      }
      hint("Eco draws fewer frames at the same speed. Tap the preview to try the effect.")
    case 1:
      color("sky", "Sky", values["sky"] as? String, 0x351455, 357)
      color("accent", "Accent", values["accent"] as? String, 0x69f2de, 318)
      let rainbow = NSButton(
        checkboxWithTitle: "Multicolor controls", target: self, action: #selector(multicolor(_:)))
      rainbow.state = values["accent"] == nil ? .on : .off
      put(rainbow, panel, 17, 282, 320, 24)
      inspectors["rainbow"] = rainbow
      menu(
        "style", "Button style", ButtonLook.allCases.map { $0.rawValue.capitalized },
        (values["style"] as? String ?? "neon").capitalized, 241)
      range("radius", "Corner radius", 0, 14, values["radius"] as? Double ?? 8, 204)
      if let animal = Scene(rawValue: scene), animal.isAnimal {
        let accentColor = (try? Settings.color(values["accent"] as? String)) ?? 0x69f2de
        let tints = animal.tints(accent: accentColor)
        let names = animal.tintNames
        color("body", names.0, values["body"] as? String, tints.body, 159)
        color("wing", names.1, values["wing"] as? String, tints.wing, 119)
        color("flame", names.2, values["flame"] as? String, tints.glow, 79)
      }
      button("Reset colors", panel, 14, 16, 131, #selector(resetColors))
    default: widgetPanel()
    }
  }
  private var fpsLabel: String {
    let rate = draft.values["fps"] as? Int ?? 16
    return fpsTitles[Settings.frameRates.firstIndex(of: rate) ?? 1]
  }
  private func hint(_ text: String) {
    let field = NSTextField(wrappingLabelWithString: text)
    field.font = .systemFont(ofSize: 12)
    field.textColor = ink(0xb8bbcc)
    put(field, panel, 18, 12, 317, 42)
  }
  @objc func multicolor(_ sender: NSButton) {
    draft.values["accent"] = sender.state == .on ? nil : "#69F2DE"
    showPanel()
    updatePreview()
  }
  @objc func resetColors() {
    if let theme = draft.themes.first(where: { $0.name == draft.selection }) {
      draft.values["sky"] = theme.sky
      draft.values["accent"] = theme.accent
    } else {
      draft.values["sky"] = nil
      draft.values["accent"] = nil
    }
    for key in ["body", "wing", "flame"] { draft.values[key] = nil }
    showPanel()
    updatePreview()
  }
  @objc func edit(_ sender: NSControl) {
    guard let key = sender.identifier?.rawValue, inspectors[key] === sender else { return }
    let value: Any
    switch sender {
    case let menu as NSPopUpButton:
      if key == "fps" {
        value = Settings.frameRates[menu.indexOfSelectedItem]
      } else {
        value = menu.title.lowercased()
      }
    case let well as NSColorWell:
      guard let c = well.color.usingColorSpace(.sRGB) else { return }
      value = String(
        format: "#%02X%02X%02X", Int(round(c.redComponent * 255)),
        Int(round(c.greenComponent * 255)), Int(round(c.blueComponent * 255)))
      if key == "accent" { (inspectors["rainbow"] as? NSButton)?.state = .off }
    case let b as NSButton: value = b.state == .on
    case let slider as NSSlider:
      let step: Double = ["density", "radius"].contains(key) ? 1 : 0.05
      let v = (slider.doubleValue / step).rounded() * step
      updateRange(key, v)
      if key == "density" { value = Int(v) } else { value = v }
    default:
      if key == "frames" {
        value = sender.stringValue.components(separatedBy: "|")
      } else {
        value = sender.stringValue
      }
    }
    if ["frames", "interval", "color", "label"].contains(key) {
      guard draft.widgets.indices.contains(slot) else { return }
      draft.widgets[slot][key] = value
    } else {
      draft.values[key] = value
    }
    if key == "scene" { showPanel() }
    updatePreview()
  }
  func widgetPanel() {
    let items = draft.widgets
    let menu = NSPopUpButton()
    menu.addItems(withTitles: ["Add widget…"] + Draft.presets.map { $0.0 })
    bind(menu, #selector(addWidget(_:)))
    menu.isEnabled = items.count < 3
    put(menu, panel, 13, 354, 211, 31)
    label("\(items.count) of 3 slots", panel, 241, 361, 104, 12)
    if items.isEmpty {
      label("No widgets yet", panel, 20, 270, 314, 17, .semibold).alignment = .center
      hint(
        "Add a clock, a tap counter or an animation. Widgets appear between the scene and your controls."
      )
      return
    }
    let slots = NSSegmentedControl()
    let names = items.map { ($0["kind"] as? String ?? "").capitalized }
    segments(slots, names, panel, 14, 308, 328, #selector(selectSlot(_:)))
    slots.selectedSegment = slot
    let item = items[slot]
    color(
      "color", "Widget tint", item["color"] as? String,
      (try? Settings.color(draft.values["accent"] as? String)) ?? 0x5efce8, 257)
    switch item["kind"] as? String {
    case "clock": toggle("clock12", "Use 12-hour time for clocks", false, 207)
    case "counter": text("label", "Label", item["label"] as? String ?? "+", 204)
    default:
      text("frames", "Frames", (item["frames"] as? [String] ?? []).joined(separator: "|"), 205)
      range(
        "interval", "Frame duration", 0.1, max(3, item["interval"] as? Double ?? 0.4),
        item["interval"] as? Double ?? 0.4, 162)
    }
    button("← Left", panel, 12, 86, 94, #selector(left)).isEnabled = slot > 0
    button("Right →", panel, 108, 86, 94, #selector(right)).isEnabled = slot + 1 < items.count
    button("Remove", panel, 229, 86, 111, #selector(removeSlot))
    switch item["kind"] as? String {
    case "frames":
      hint("Separate frames with |, like ✧|✦|★. Use up to 8 characters per frame. Tap to pause.")
    case "counter":
      hint("Use up to four characters. Tap to count. Applying a layout resets the count.")
    default: hint("Time follows your Mac’s local time zone.")
    }
  }
  @objc func selectSlot(_ sender: NSSegmentedControl) {
    slot = sender.selectedSegment
    showPanel()
  }
  @objc func addWidget(_ sender: NSPopUpButton) {
    let i = sender.indexOfSelectedItem - 1
    guard Draft.presets.indices.contains(i), draft.widgets.count < 3 else { return }
    draft.widgets.append(Draft.presets[i].1)
    slot = draft.widgets.count - 1
    showPanel()
    updatePreview()
  }
  @objc func removeSlot() {
    guard draft.widgets.indices.contains(slot) else { return }
    draft.widgets.remove(at: slot)
    slot = max(0, slot - 1)
    showPanel()
    updatePreview()
  }
  func move(_ by: Int) {
    guard draft.widgets.indices.contains(slot + by) else { return }
    draft.widgets.swapAt(slot, slot + by)
    slot += by
    showPanel()
    updatePreview()
  }
  @objc func left() { move(-1) }
  @objc func right() { move(1) }

  func refreshPresets() {
    presets.removeAllItems()
    presets.addItems(withTitles: ["My layouts"] + draft.layouts.keys.sorted())
    if !draft.layouts.isEmpty {
      presets.menu?.addItem(.separator())
      let remove = NSMenuItem(
        title: "Delete a layout…", action: #selector(removeLayout), keyEquivalent: "")
      remove.target = self
      presets.menu?.addItem(remove)
    }
    bind(presets, #selector(loadLayout))
  }
  @objc func loadLayout() {
    guard presets.indexOfSelectedItem > 0, let data = draft.layouts[presets.title] else { return }
    reload(data)
    presets.selectItem(at: 0)
  }
  @objc func removeLayout() {
    presets.selectItem(at: 0)
    guard let window else { return }
    let popup = NSPopUpButton(frame: NSMakeRect(0, 0, 248, 30))
    popup.addItems(withTitles: draft.layouts.keys.sorted())
    let alert = NSAlert()
    alert.messageText = "Delete a saved layout?"
    alert.informativeText = "The current Touch Bar and preview won’t change."
    alert.accessoryView = popup
    alert.addButton(withTitle: "Cancel")
    alert.addButton(withTitle: "Delete").hasDestructiveAction = true
    alert.beginSheetModal(for: window) { [weak self] response in
      guard let self, response == .alertSecondButtonReturn else { return }
      self.draft.deleteLayout(popup.title)
      self.refreshPresets()
    }
  }
  @objc func saveLayout() {
    guard valid, let window else { return }
    let alert = NSAlert()
    alert.messageText = "Save a copy of this layout"
    alert.informativeText = "Choose it later from My layouts. Your active Touch Bar stays as it is."
    let name = NSTextField(frame: NSMakeRect(0, 0, 250, 24))
    name.placeholderString = "Layout name"
    alert.accessoryView = name
    alert.addButton(withTitle: "Save")
    alert.addButton(withTitle: "Cancel")
    alert.window.initialFirstResponder = name
    alert.beginSheetModal(for: window) { [weak self] response in
      guard let self, response == .alertFirstButtonReturn else { return }
      do {
        try self.draft.storeLayout(name.stringValue)
        self.refreshPresets()
        self.message.stringValue = "Saved in My layouts."
      } catch { self.message.stringValue = error.localizedDescription }
    }
  }
}
