import AppKit

final class Draft {
  typealias Object = [String: Any]
  var category = "All"
  var query = ""
  var favoritesOnly = false
  let themes: [Theme]
  var values: Object = [:]
  var message = ""
  var selection = "Dragon Flight"
  var apply: ((Settings) -> Void)?
  var advanced: ((String) -> Void)?
  let defaults: UserDefaults
  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    let url = Bundle.main.url(forResource: "themes", withExtension: "json")!
    themes = try! JSONDecoder().decode([Theme].self, from: Data(contentsOf: url))
  }
  var data: Data {
    try! JSONSerialization.data(withJSONObject: values, options: [.prettyPrinted, .sortedKeys])
  }
  var widgets: [Object] {
    get { values["widgets"] as? [Object] ?? [] }
    set { values["widgets"] = newValue }
  }
  func load(_ data: Data) {
    guard (try? Settings.decode(data)) != nil,
      let object = try? JSONSerialization.jsonObject(with: data) as? Object
    else {
      message = "Open Advanced to repair invalid settings."
      return
    }
    values = object
    selection = object["name"] as? String ?? (object.isEmpty ? "Dragon Flight" : "Custom")
  }
  func choose(_ theme: Theme) {
    selection = theme.name
    values.merge([
      "name": theme.name, "scene": theme.scene.rawValue, "sky": theme.sky, "speed": theme.speed,
    ]) { _, new in new }
    values["accent"] = theme.accent
    for key in ["flame", "body", "wing"] { values.removeValue(forKey: key) }
  }
  static let presets: [(String, Draft.Object)] = [
    ("Local time", ["kind": "clock"]), ("XP counter", ["kind": "counter", "label": "XP"]),
    ("Coffee count", ["kind": "counter", "label": "☕"]),
    ("Starlight", ["kind": "frames", "frames": ["✦ · ·", "· ✦ ·", "· · ✦", "· ✦ ·"]]),
    ("Moon phases", ["kind": "frames", "frames": ["🌑", "🌒", "🌓", "🌔", "🌕", "🌖", "🌗", "🌘"]]),
    ("Heartbeat", ["kind": "frames", "frames": ["♡", "♥", "♡", "·"]]),
    ("Wave", ["kind": "frames", "frames": ["▁▃▅▇", "▃▅▇▅", "▅▇▅▃", "▇▅▃▁"]]),
  ]
  lazy var favorites: Set<String> = Set(
    (defaults.string(forKey: "favorites") ?? "").split(separator: "|").map(String.init))
  var matches: [Int] {
    themes.indices.filter {
      themes[$0].matches(query, category: category)
        && (!favoritesOnly || favorites.contains(themes[$0].name))
    }
  }
  func toggleFavorite(_ name: String) {
    if !favorites.insert(name).inserted { favorites.remove(name) }
    defaults.set(favorites.sorted().joined(separator: "|"), forKey: "favorites")
  }
  func save(to file: URL) {
    do {
      let snapshot = data
      let settings = try Settings.decode(snapshot)
      try FileManager.default.createDirectory(
        at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
      try snapshot.write(to: file, options: .atomic)
      apply?(settings)
      message = "Saved and applied."
    } catch { message = error.localizedDescription }
  }
}

extension Draft {
  var layouts: [String: Data] {
    defaults.dictionary(forKey: "savedLayouts") as? [String: Data] ?? [:]
  }
  func deleteLayout(_ name: String) {
    var all = layouts
    all.removeValue(forKey: name)
    defaults.set(all, forKey: "savedLayouts")
  }
  func storeLayout(_ input: String) throws {
    let name = input.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !name.isEmpty, name.count <= 36, name != "My layouts", name != "Delete a layout…" else {
      throw Settings.Invalid("Choose a layout name with 1–36 characters.")
    }
    var all = layouts
    guard all[name] == nil else {
      throw Settings.Invalid("That name is taken. Choose another name.")
    }
    let snapshot = data
    _ = try Settings.decode(snapshot)
    all[name] = snapshot
    defaults.set(all, forKey: "savedLayouts")
  }
}
