import Foundation

@main struct SettingsTests {
  static func main() throws {
    func parse(_ json: String) throws -> Settings {
      try Settings.decode(Data(json.utf8))
    }
    let standard = try parse("{}")
    precondition(standard.widgets.isEmpty && standard.speed == 1)
    let sample = try Settings.decode(Data(contentsOf: URL(fileURLWithPath: "Example.json")))
    precondition(sample.widgets.count == 3 && sample.widgets[0].frames.count > 1)
    precondition(sample.widgets[0].frame(at: 0) != sample.widgets[0].frame(at: 0.4))
    for invalid in [
      #"{"speed":0}"#, #"{"accent":"blue"}"#, #"{"widgets":[{}]}"#,
      #"{"widgets":[{"kind":"script"}]}"#, #"{"widgets":[{"kind":"frames","frames":[]}]}"#,
      #"{"widgets":[{"kind":"clock"},{"kind":"clock"},{"kind":"clock"},{"kind":"clock"}]}"#,
    ] {
      precondition((try? parse(invalid)) == nil, invalid)
    }
    print("PASS defaults, sample, animation timing, invalid configurations")
  }
}
