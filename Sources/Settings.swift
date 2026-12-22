import Foundation

enum Scene: String, Codable, CaseIterable {
  case dragon, aurora, waves, fireflies, meteors, rain, orbit, pulse
}
enum ButtonLook: String, Codable, CaseIterable { case neon, outline, solid }
struct Theme: Codable {
  let name, category, sky: String
  let accent: String?
  let speed: Double
  let scene: Scene
  var json: String { String(decoding: try! JSONEncoder().encode(self), as: UTF8.self) }
  func matches(_ query: String, category selected: String) -> Bool {
    (selected == "All" || category == selected)
      && (query.isEmpty
        || "\(name) \(category) \(scene.rawValue)".localizedCaseInsensitiveContains(query))
  }
}
struct Settings: Decodable {
  struct Invalid: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
  }
  static func color(_ string: String?) throws -> Int? {
    guard let string else { return nil }
    guard string.first == "#", string.utf8.count == 7,
      string.dropFirst().allSatisfy({ $0.isHexDigit }),
      let value = Int(string.dropFirst(), radix: 16)
    else {
      throw Invalid("Use a six-digit hex color like #5EFCE8.")
    }
    return value
  }
  struct Widget: Decodable {
    enum Kind: String, Decodable { case clock, counter, frames }
    let kind: Kind
    let frames: [String]
    let interval: Double
    let label: String
    let color: Int?
    enum Key: String, CodingKey { case kind, frames, interval, label, color }
    init(from decoder: Decoder) throws {
      let c = try decoder.container(keyedBy: Key.self)
      kind = try c.decode(Kind.self, forKey: .kind)
      frames = try c.decodeIfPresent([String].self, forKey: .frames) ?? []
      interval = try c.decodeIfPresent(Double.self, forKey: .interval) ?? 0.4
      label = try c.decodeIfPresent(String.self, forKey: .label) ?? "+"
      color = try Settings.color(c.decodeIfPresent(String.self, forKey: .color))
      guard (0.1...60).contains(interval), label.count <= 4 else {
        throw Invalid("Use 0.1–60 seconds and a label of up to four characters.")
      }
      if kind == .frames {
        guard (1...60).contains(frames.count), frames.allSatisfy({ (1...8).contains($0.count) })
        else { throw Invalid("Add 1–60 frames with 1–8 characters each.") }
      }
    }
    func frame(at time: Double) -> String {
      guard !frames.isEmpty else { return "" }
      return frames[Int(time / interval) % frames.count]
    }
  }
  let widgets: [Widget]
  let speed: Double
  let sky: Int?
  let accent: Int?
  let scene: Scene
  let style: ButtonLook
  let density: Int
  let badge: String
  let stars: Bool
  let radius: Double
  let body, wing, flame: Int?
  let planets, aliens, clock12: Bool
  let fps: Int
  enum Key: String, CodingKey {
    case body, wing, flame, planets, aliens, clock12, fps
    case widgets, speed, sky, accent, scene, style, density, badge, stars, radius
  }
  init(from decoder: Decoder) throws {
    let c = try decoder.container(keyedBy: Key.self)
    body = try Self.color(c.decodeIfPresent(String.self, forKey: .body))
    wing = try Self.color(c.decodeIfPresent(String.self, forKey: .wing))
    flame = try Self.color(c.decodeIfPresent(String.self, forKey: .flame))
    planets = try c.decodeIfPresent(Bool.self, forKey: .planets) ?? true
    aliens = try c.decodeIfPresent(Bool.self, forKey: .aliens) ?? true
    clock12 = try c.decodeIfPresent(Bool.self, forKey: .clock12) ?? false
    fps = try c.decodeIfPresent(Int.self, forKey: .fps) ?? 16
    guard [10, 16, 24].contains(fps) else {
      throw Invalid("Choose 10, 16 or 24 frames per second.")
    }
    scene = try c.decodeIfPresent(Scene.self, forKey: .scene) ?? .dragon
    style = try c.decodeIfPresent(ButtonLook.self, forKey: .style) ?? .neon
    density = try c.decodeIfPresent(Int.self, forKey: .density) ?? 3
    stars = try c.decodeIfPresent(Bool.self, forKey: .stars) ?? true
    radius = try c.decodeIfPresent(Double.self, forKey: .radius) ?? 8
    badge = try c.decodeIfPresent(String.self, forKey: .badge) ?? "KING"
    guard (1...5).contains(density), (0...14).contains(radius), (1...4).contains(badge.count) else {
      throw Invalid("Use density 1–5, radius 0–14 and a badge of 1–4 characters.")
    }
    widgets = try c.decodeIfPresent([Widget].self, forKey: .widgets) ?? []
    speed = try c.decodeIfPresent(Double.self, forKey: .speed) ?? 1
    sky = try Self.color(c.decodeIfPresent(String.self, forKey: .sky))
    accent = try Self.color(c.decodeIfPresent(String.self, forKey: .accent))
    guard widgets.count <= 3, (0.25...3).contains(speed) else {
      throw Invalid("Use up to three widgets and a speed between 0.25 and 3.")
    }
  }
  static func decode(_ data: Data) throws -> Settings {
    guard data.count <= 65536 else { throw Invalid("Keep settings under 64 KB.") }
    do { return try JSONDecoder().decode(Self.self, from: data) } catch let error as Invalid {
      throw error
    } catch {
      throw Invalid("Check JSON syntax, field types, scene names and widget kinds.")
    }
  }
}
