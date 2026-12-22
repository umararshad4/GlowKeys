import AppKit

extension App {
  func renderDemo() {
    let window = NSWindow(
      contentRect: strip.bounds, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = strip
    window.appearance = NSAppearance(named: .darkAqua)
    for i in 0...88 {
      autoreleasepool {
        if i == 88 {
          configure(
            try! Settings.decode(
              Data(contentsOf: Bundle.main.url(forResource: "Example", withExtension: "json")!)))
        }
        flight.time = Double(i) / 12
        if i == 9 { flight.tap(flight.position()) }
        if i == 38 { flight.fire(590) }
        if i == 62 { flight.aim = nil }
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
