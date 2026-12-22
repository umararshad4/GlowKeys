import Foundation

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
  enum Key: String, CodingKey { case widgets, speed, sky, accent }
  init(from decoder: Decoder) throws {
    let c = try decoder.container(keyedBy: Key.self)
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
      throw Invalid("Check JSON syntax, field types and widget kinds (clock, frames or counter).")
    }
  }
}
