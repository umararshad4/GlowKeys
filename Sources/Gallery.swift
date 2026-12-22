import SwiftUI

final class Draft: ObservableObject {
  typealias Object = [String: Any]
  @Published var category = "All"
  @Published var query = ""
  @Published var favoritesOnly = false
  let themes: [Theme]
  @Published var values: Object = [:] { didSet { message = "" } }
  @Published var message = ""
  @Published var selection = "Dragon Flight"
  var apply: ((Settings) -> Void)?
  var advanced: ((String) -> Void)?
  init() {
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
  }
  func field<T>(_ key: String, _ fallback: T) -> Binding<T> {
    Binding(get: { self.values[key] as? T ?? fallback }, set: { self.values[key] = $0 })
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

struct StripPreview: NSViewRepresentable {
  let settings: Settings
  class Surface: NSView {
    let flight = Flight()
    let controls = Controls()
    var tiles = [Tile]()
    var timer: Timer?
    override init(frame: NSRect) {
      super.init(frame: frame)
      addSubview(flight)
      addSubview(controls)
      flight.clipsToBounds = true
      controls.frame.origin = pt(660, 0)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layout() {
      super.layout()
      bounds = NSMakeRect(0, 0, 1004, 30)
    }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override func viewDidMoveToWindow() {
      timer?.invalidate()
      guard window != nil else { return }
      timer = Timer.scheduledTimer(withTimeInterval: 1 / 16.0, repeats: true) { [weak self] timer in
        guard let self else {
          timer.invalidate()
          return
        }
        guard self.window?.isVisible == true,
          !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        else { return }
        self.flight.step()
        self.tiles.forEach { $0.update(self.flight.time) }
      }
    }
  }
  func makeNSView(context: Context) -> Surface { Surface(frame: NSMakeRect(0, 0, 1004, 30)) }
  func updateNSView(_ view: Surface, context: Context) {
    view.tiles.forEach { $0.removeFromSuperview() }
    view.tiles = layoutStrip(view, view.flight, view.controls, settings)
  }
}

struct Gallery: View {
  @ObservedObject var draft: Draft
  @AppStorage("favorites") private var saved = ""
  private var favorites: Set<String> { Set(saved.split(separator: "|").map(String.init)) }
  private var filtered: [Theme] {
    draft.themes.filter {
      $0.matches(draft.query, category: draft.category)
        && (!draft.favoritesOnly || favorites.contains($0.name))
    }
  }
  private let widgets: [(String, Draft.Object)] = [
    ("Local time", ["kind": "clock"]), ("XP counter", ["kind": "counter", "label": "XP"]),
    ("Coffee count", ["kind": "counter", "label": "☕"]),
    ("Starlight", ["kind": "frames", "frames": ["✦ · ·", "· ✦ ·", "· · ✦", "· ✦ ·"]]),
    ("Moon phases", ["kind": "frames", "frames": ["🌑", "🌒", "🌓", "🌔", "🌕", "🌖", "🌗", "🌘"]]),
    ("Heartbeat", ["kind": "frames", "frames": ["♡", "♥", "♡", "·"]]),
    ("Wave", ["kind": "frames", "frames": ["▁▃▅▇", "▃▅▇▅", "▅▇▅▃", "▇▅▃▁"]]),
  ]
  func picker(_ key: String, _ label: String, _ fallback: Int) -> some View {
    ColorPicker(
      label,
      selection: Binding(
        get: {
          let hex = (try? Settings.color(draft.values[key] as? String)) ?? fallback
          return Color(nsColor: ink(hex))
        },
        set: { color in
          guard let c = NSColor(color).usingColorSpace(.sRGB) else { return }
          draft.values[key] = String(
            format: "#%02X%02X%02X", Int(c.redComponent * 255), Int(c.greenComponent * 255),
            Int(c.blueComponent * 255))
        }), supportsOpacity: false)
  }
  var inspector: some View {
    Form {
      Section("Motion") {
        Picker("Animation", selection: draft.field("scene", "dragon")) {
          ForEach(Scene.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0.rawValue) }
        }
        Slider(value: draft.field("speed", 1.0), in: 0.25...3, step: 0.05) {
          Text("Speed \(draft.field("speed",1.0).wrappedValue,specifier:"%.2f")×")
        }
        Stepper(
          "Density  \(draft.field("density",3).wrappedValue)", value: draft.field("density", 3),
          in: 1...5)
        Toggle("Stars", isOn: draft.field("stars", true))
        if draft.field("scene", "dragon").wrappedValue == "dragon" {
          TextField("Badge", text: draft.field("badge", "KING")).help("One to four characters")
        }
      }
      Section("Appearance") {
        HStack {
          picker("sky", "Sky", 0x351455)
          Spacer()
          picker("accent", "Accent", 0x69f2de)
        }
        Toggle(
          "Multicolor buttons",
          isOn: Binding(
            get: { draft.values["accent"] == nil },
            set: { draft.values["accent"] = $0 ? nil : "#69F2DE" }))
        Picker("Buttons", selection: draft.field("style", "neon")) {
          ForEach(ButtonLook.allCases, id: \.self) {
            Text($0.rawValue.capitalized).tag($0.rawValue)
          }
        }.pickerStyle(.segmented)
        Slider(value: draft.field("radius", 8.0), in: 0...14, step: 1) { Text("Corners") }
      }
      Section("Widgets · \(draft.widgets.count) of 3") {
        ForEach(draft.widgets.indices, id: \.self) { i in
          let item = draft.widgets[i]
          HStack {
            Text((item["label"] as? String) ?? (item["frames"] as? [String])?.first ?? "Clock")
            Spacer()
            Button {
              draft.widgets.swapAt(i, i - 1)
            } label: {
              Image(systemName: "arrow.up")
            }.disabled(i == 0).help("Move up")
            Button {
              draft.widgets.remove(at: i)
            } label: {
              Image(systemName: "xmark")
            }.help("Remove widget")
          }.buttonStyle(.borderless)
        }
        Menu("Add widget") {
          ForEach(widgets.indices, id: \.self) { i in
            Button(widgets[i].0) { draft.widgets.append(widgets[i].1) }
          }
        }.disabled(draft.widgets.count >= 3)
      }
    }.formStyle(.grouped).frame(width: 316)
  }
  func card(_ theme: Theme) -> some View {
    let selected = theme.name == draft.selection
    return VStack(alignment: .leading, spacing: 9) {
      HStack {
        Text(theme.name).font(.headline)
        Spacer()
        Button {
          var next = favorites
          if !next.insert(theme.name).inserted { next.remove(theme.name) }
          saved = next.sorted().joined(separator: "|")
        } label: {
          Image(systemName: favorites.contains(theme.name) ? "heart.fill" : "heart")
            .foregroundStyle(.pink)
        }
        .buttonStyle(.plain).accessibilityLabel("Favorite \(theme.name)")
      }
      Button {
        draft.choose(theme)
      } label: {
        VStack(alignment: .leading, spacing: 8) {
          if let index = draft.themes.firstIndex(where: { $0.name == theme.name }),
            let url = Bundle.main.url(forResource: String(index), withExtension: "png"),
            let image = NSImage(contentsOf: url)
          {
            GeometryReader { geo in
              Image(nsImage: image).resizable().scaledToFill().frame(
                width: geo.size.width, height: 34, alignment: .leading
              ).clipped()
            }.frame(height: 34).clipShape(RoundedRectangle(cornerRadius: 6))
          }
          HStack {
            Text(theme.scene.rawValue.capitalized).foregroundStyle(.secondary)
            Spacer()
            Text("\(theme.speed,specifier:"%.2g")×")
            if selected { Image(systemName: "checkmark.circle.fill").foregroundStyle(.mint) }
          }.font(.caption)
        }.contentShape(Rectangle())
      }.buttonStyle(.plain).accessibilityLabel("Preview \(theme.name)")
    }.padding(12).background(
      .white.opacity(selected ? 0.12 : 0.05), in: RoundedRectangle(cornerRadius: 12)
    )
    .overlay(
      RoundedRectangle(cornerRadius: 12).stroke(selected ? Color.mint : Color.white.opacity(0.1)))
  }
  var browser: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        Image(systemName: "magnifyingglass")
        TextField("Search themes or animations", text: $draft.query).textFieldStyle(.plain)
        Toggle("Favorites", isOn: $draft.favoritesOnly).toggleStyle(.button)
      }
      Picker("Category", selection: $draft.category) {
        ForEach(["All"] + Set(draft.themes.map(\.category)).sorted(), id: \.self) { Text($0) }
      }.pickerStyle(.segmented).labelsHidden()
      if filtered.isEmpty {
        ContentUnavailableView {
          Label("No matching themes", systemImage: "magnifyingglass")
        } actions: {
          Button("Clear filters") {
            draft.query = ""
            draft.category = "All"
            draft.favoritesOnly = false
          }
        }
      } else {
        ScrollView {
          LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(filtered, id: \.name) { card($0) }
          }.padding(2)
        }
      }
    }.padding(20)
  }
  var body: some View {
    VStack(spacing: 0) {
      HStack {
        Text("GlowKeys").font(.title2.bold())
        Text(" /  " + draft.selection).foregroundStyle(.secondary)
        Spacer()
        Button("Advanced…") { draft.advanced?(String(decoding: draft.data, as: UTF8.self)) }
      }.padding(.horizontal, 20).padding(.vertical, 12)
      if let valid = try? Settings.decode(draft.data) {
        StripPreview(settings: valid).frame(height: 30).background(.black).clipShape(
          RoundedRectangle(cornerRadius: 7)
        ).padding(.horizontal, 20)
      } else {
        Text("Check your settings to preview this theme.").frame(height: 30)
      }
      HStack(spacing: 0) {
        browser
        Divider()
        inspector
      }
      Divider()
      HStack {
        Button("Defaults") { draft.load(Data("{}".utf8)) }
        Text(draft.message).foregroundStyle(.secondary)
        Spacer()
        Button("Save and apply") { draft.save(to: Studio.file) }.keyboardShortcut(.defaultAction)
          .buttonStyle(.borderedProminent)
      }.padding(16)
    }.frame(width: 924, height: 638).preferredColorScheme(.dark)
  }
}
final class GalleryWindow: NSWindowController {
  let draft = Draft()
  init() {
    let window = NSWindow(
      contentRect: NSMakeRect(0, 0, 924, 638), styleMask: [.titled, .closable, .miniaturizable],
      backing: .buffered, defer: false)
    super.init(window: window)
    window.title = "Customize GlowKeys"
    window.contentView = NSHostingView(rootView: Gallery(draft: draft))
    window.center()
  }
  required init?(coder: NSCoder) { fatalError() }
}
