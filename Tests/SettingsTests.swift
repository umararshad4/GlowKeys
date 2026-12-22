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
    let themes = try JSONDecoder().decode(
      [Theme].self, from: Data(contentsOf: URL(fileURLWithPath: "site/themes.json")))
    precondition(themes.count == 24 && Set(themes.map(\.name)).count == 24)
    precondition(Set(themes.map(\.scene)) == Set(Scene.allCases))
    for theme in themes {
      let choice = try parse(theme.json)
      precondition(choice.scene == theme.scene && choice.speed == theme.speed)
    }
    precondition(standard.scene == .dragon && standard.badge == "KING")
    precondition(themes.filter { $0.matches("tide", category: "Water") }.count == 1)
    let custom = try parse(
      ##"{"body":"#FF7788","wing":"#EE2233","flame":"#FF0000","aliens":false,"planets":false,"fps":10,"clock12":true}"##
    )
    precondition(custom.body == 0xFF7788 && custom.wing == 0xEE2233 && custom.flame == 0xFF0000)
    precondition(!custom.aliens && !custom.planets && custom.fps == 10 && custom.clock12)
    precondition(standard.fps == 16 && standard.body == nil && standard.aliens && standard.planets)
    for invalid in [
      #"{"body":"banana"}"#, #"{"fps":0}"#, #"{"fps":999}"#,
      #"{"scene":"bad"}"#, #"{"density":0}"#, #"{"badge":"TOO LONG"}"#, #"{"style":"broken"}"#,
      #"{"speed":0}"#, #"{"accent":"blue"}"#, #"{"widgets":[{}]}"#,
      #"{"widgets":[{"kind":"script"}]}"#, #"{"widgets":[{"kind":"frames","frames":[]}]}"#,
      #"{"widgets":[{"kind":"clock"},{"kind":"clock"},{"kind":"clock"},{"kind":"clock"}]}"#,
    ] {
      precondition((try? parse(invalid)) == nil, invalid)
    }
    print("PASS defaults, sample, animation timing, invalid configurations")
  }
}
