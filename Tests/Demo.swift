import AppKit

extension App {
  func renderDemo() {
    let window = NSWindow(
      contentRect: strip.bounds, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = strip
    window.appearance = NSAppearance(named: .darkAqua)
    let args = Array(CommandLine.arguments.dropFirst())
    // `preview <index>` renders a 24 fps, six-second website clip. No arguments renders the docs reel.
    let preview = args.first == "preview"
    let theme = (preview ? args.dropFirst().first : args.first).flatMap(Int.init)
    let rate = preview ? 24 : 12
    let last = preview ? 143 : (theme == nil ? 88 : 71)
    let tapFrame = preview ? 18 : 9
    let lureFrame = preview ? 76 : 38
    let releaseFrame = preview ? 124 : 62
    if let theme {
      let data = try! Data(contentsOf: URL(fileURLWithPath: "site/themes.json"))
      let preset = try! JSONDecoder().decode([Theme].self, from: data)[theme]
      configure(try! Settings.decode(Data(preset.json.utf8)))
    }
    for i in 0...last {
      autoreleasepool {
        if !preview && i == 88 {
          configure(
            try! Settings.decode(
              Data(contentsOf: Bundle.main.url(forResource: "Example", withExtension: "json")!)))
        }
        flight.time = Double(i) / Double(rate) * flight.speed
        // Mirror Flight.step so the lure eases back to cruising instead of jumping.
        if preview && flight.aim != nil && flight.time - flight.began > 1.9 { flight.aim = nil }
        if flight.scene.isAnimal && i == tapFrame { flight.tap(flight.position()) }
        if i == lureFrame { flight.tap(590) }
        if !preview && i == releaseFrame { flight.aim = nil }
        flight.needsDisplay = true
        strip.layoutSubtreeIfNeeded()
        let bitmap = NSBitmapImageRep(
          bitmapDataPlanes: nil, pixelsWide: 2008, pixelsHigh: 60, bitsPerSample: 8,
          samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
          bytesPerRow: 0, bitsPerPixel: 0)!
        bitmap.size = strip.bounds.size
        strip.cacheDisplay(in: strip.bounds, to: bitmap)
        try! bitmap.representation(using: .png, properties: [:])!.write(
          to: URL(fileURLWithPath: "build/frame\(i).png"))
      }
    }
  }
}
