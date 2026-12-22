import AppKit

/// Smoke checks for the packaged app’s --check path. Isolate all preferences.
func checkEditor() {
  let key = "GlowKeysChecks." + UUID().uuidString
  let defaults = UserDefaults(suiteName: key)!
  let file = FileManager.default.temporaryDirectory.appendingPathComponent(key)
  defer {
    defaults.removePersistentDomain(forName: key)
    try? FileManager.default.removeItem(at: file)
  }
  let draft = Draft(defaults: defaults)
  weak var released: GalleryWindow?
  autoreleasepool {
    let ui = GalleryWindow(file: file, draft: draft)
    released = ui
    precondition(ui.cards.count == 6)
    ui.query.stringValue = "tide"
    ui.filterChanged()
    precondition(ui.cards.count == 1)
    ui.selectTheme(ui.cards[0])
    precondition(ui.flight.scene == .waves)
    draft.toggleFavorite("Glass Tide")
    precondition(Draft(defaults: defaults).favorites == ["Glass Tide"])
    ui.clearFilters()
    ui.selectTheme(ui.cards[0])
    let speed = ui.inspectors["fps"] as! NSPopUpButton
    speed.selectItem(at: 0)
    ui.edit(speed)
    ui.tabs.selectedSegment = 1
    ui.showPanel()
    let tint = ui.inspectors["wing"] as! NSColorWell
    tint.color = ink(0x1166ee)
    ui.edit(tint)
    precondition(ui.flight.wingTint == 0x1166ee)
    ui.tabs.selectedSegment = 2
    ui.showPanel()
    let menu = ui.panel.subviews.compactMap { $0 as? NSPopUpButton }.first!
    menu.selectItem(at: 1)
    ui.addWidget(menu)
    menu.selectItem(at: 4)
    ui.addWidget(menu)
    let frames = ui.inspectors["frames"]!
    frames.stringValue = "A|B|C"
    ui.edit(frames)
    ui.left()
    precondition(ui.tiles[0].widget.frames == ["A", "B", "C"])
    ui.save()
    let data = try! Data(contentsOf: file)
    let settings = try! Settings.decode(data)
    precondition(settings.fps == 10 && settings.wing == 0x1166ee)
    try! draft.storeLayout("My night")
    precondition((try? draft.storeLayout("My night")) == nil)
    ui.removeSlot()
    precondition(ui.tiles.count == 1)
    ui.revert()
    precondition(ui.tiles.count == 2)
    ui.defaults()
    ui.refreshPresets()
    ui.presets.selectItem(at: 1)
    ui.loadLayout()
    precondition(ui.tiles.count == 2 && ui.flight.wingTint == 0x1166ee)
    draft.deleteLayout("My night")
    precondition(draft.layouts.isEmpty)
    ui.window?.close()
    precondition(ui.timer == nil)
  }
  precondition(released == nil)
  print(
    "PASS editor filters, favorites, tint, frame rate, widget editing, saved layouts, revert and release"
  )
}
