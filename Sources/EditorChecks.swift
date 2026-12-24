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
    precondition(ui.category.numberOfItems == 11 && ui.category.titleOfSelectedItem == "All")
    ui.category.selectItem(withTitle: "Animals")
    ui.filterChanged()
    precondition(ui.draft.matches.count == 12 && ui.cards.count == 6)
    ui.query.stringValue = "whale"
    ui.filterChanged()
    precondition(ui.draft.matches.count == 4 && ui.cards.count == 4)
    ui.clearFilters()
    precondition(ui.category.indexOfSelectedItem == 0 && ui.cards.count == 6)
    ui.query.stringValue = "tide"
    ui.filterChanged()
    precondition(ui.cards.count == 1)
    ui.selectTheme(ui.cards[0])
    precondition(ui.flight.scene == .waves)
    draft.toggleFavorite("Glass Tide")
    precondition(Draft(defaults: defaults).favorites == ["Glass Tide"])
    ui.clearFilters()
    ui.selectTheme(ui.cards[0])
    let sceneMenu = ui.inspectors["scene"] as! NSPopUpButton
    sceneMenu.selectItem(withTitle: "Phoenix")
    ui.edit(sceneMenu)
    precondition(ui.flight.scene == .phoenix)
    let speed = ui.inspectors["fps"] as! NSPopUpButton
    precondition(speed.numberOfItems == Settings.frameRates.count)
    speed.selectItem(at: 4)
    ui.edit(speed)
    precondition(ui.draft.values["fps"] as? Int == 60 && ui.timerRate == 24)
    ui.tabs.selectedSegment = 1
    ui.showPanel()
    precondition(ui.inspectors["body"] is NSColorWell && ui.inspectors["flame"] is NSColorWell)
    let tint = ui.inspectors["wing"] as! NSColorWell
    tint.color = ink(0x1166ee)
    ui.edit(tint)
    precondition(ui.flight.wingTint == 0x1166ee)
    ui.save()
    let phoenix = try! Settings.decode(try! Data(contentsOf: file))
    precondition(phoenix.fps == 60 && phoenix.scene == .phoenix && phoenix.wing == 0x1166ee)
    ui.tabs.selectedSegment = 0
    ui.showPanel()
    let standardRate = ui.inspectors["fps"] as! NSPopUpButton
    standardRate.selectItem(at: 0)
    ui.edit(standardRate)
    precondition(ui.draft.values["fps"] as? Int == 10 && ui.timerRate == 12)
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
    "PASS editor category and search filters, favorites, animal color wells, 30/60 fps, widget editing, saved layouts, revert and release"
  )
}
