import AppKit

func clamp01(_ x: CGFloat) -> CGFloat { max(0, min(1, x)) }
func smooth(_ x: CGFloat) -> CGFloat {
  let k = clamp01(x)
  return k * k * (3 - 2 * k)
}
func wrapAround(_ n: CGFloat, _ length: CGFloat) -> CGFloat {
  n - floor(n / length) * length
}
/// 0 → 1 → 0 envelope over the two seconds a badge stays visible.
func burst(_ remaining: CGFloat) -> CGFloat {
  sin(clamp01((2 - remaining) / 2) * .pi)
}
func turn(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat) -> P {
  P(x: x * cos(a) - y * sin(a), y: x * sin(a) + y * cos(a))
}
func line(_ c: Int, _ a: CGFloat, _ width: CGFloat, _ pts: [P]) {
  guard let first = pts.first else { return }
  let path = NSBezierPath()
  path.move(to: first)
  for p in pts.dropFirst() { path.line(to: p) }
  ink(c, a).setStroke()
  path.lineWidth = width
  path.stroke()
}
func ringStroke(
  _ c: Int, _ a: CGFloat, _ width: CGFloat, _ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat
) {
  let path = NSBezierPath(ovalIn: NSMakeRect(x - rx, y - ry, rx * 2, ry * 2))
  ink(c, a).setStroke()
  path.lineWidth = width
  path.stroke()
}
/// Filled shape built from an outline. Adds a rounded feel without many vertices.
func blob(_ c: Int, _ a: CGFloat, _ pts: [P]) {
  poly(c, pts, a)
}

enum PlanetFace { case bands, continents, ice, rocky }

private func ringPass(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ accent: Int, front: Bool) {
  let ctx = NSGraphicsContext.current!.cgContext
  ctx.saveGState()
  ctx.translateBy(x: cx, y: cy)
  ctx.rotate(by: -0.30)
  ctx.clip(to: CGRect(x: -r * 3, y: front ? -r * 1.4 : 0, width: r * 6, height: r * 1.4))
  let tint = front ? mixHex(accent, 0xffffff, 0.35) : mixHex(accent, 0x150c3a, 0.45)
  ink(tint, front ? 0.9 : 0.72).setStroke()
  for (scale, width) in [(1.98, 0.7), (1.74, 1.5), (1.56, 0.55)] as [(CGFloat, CGFloat)] {
    let rx = r * scale, ry = r * scale * 0.27
    let path = NSBezierPath(ovalIn: NSMakeRect(-rx, -ry, rx * 2, ry * 2))
    path.lineWidth = width
    path.stroke()
  }
  ctx.restoreGState()
}

/// A small, softly lit world. `spin` is in radians and drives surface motion.
func planet(
  _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ base: Int, _ accent: Int, _ face: PlanetFace,
  spin a: CGFloat, ring: Bool = false
) {
  let ctx = NSGraphicsContext.current!.cgContext
  dot(cx, cy, r * 1.36, accent, 0.09)
  dot(cx, cy, r * 1.17, accent, 0.16)
  if ring { ringPass(cx, cy, r, accent, front: false) }
  ctx.saveGState()
  ctx.addEllipse(in: NSMakeRect(cx - r, cy - r, r * 2, r * 2))
  ctx.clip()
  dot(cx, cy, r, base)
  switch face {
  case .bands:
    for k in 0..<7 {
      let f = (CGFloat(k) + 0.5) / 7
      let yy = cy + r - f * 2 * r
      let h = r * (0.09 + 0.05 * sin(CGFloat(k) * 1.9 + 0.4))
      let tone =
        k % 3 == 0
        ? mixHex(base, accent, 0.5)
        : k % 3 == 1 ? mixHex(base, 0x130a30, 0.32) : mixHex(base, 0xffffff, 0.16)
      dot(cx, yy, r * 1.12, tone, 0.72, max(0.01, h / (r * 1.12)))
    }
    let side = cos(a)
    if side > 0.05 {
      dot(cx + r * 0.5 * sin(a), cy - r * 0.2, r * 0.22 * side, mixHex(base, 0xffffff, 0.5), 0.75, 0.55)
    }
  case .ice:
    for k in 0..<5 {
      let f = (CGFloat(k) + 0.5) / 5
      let yy = cy + r - f * 2 * r
      dot(
        cx, yy, r * 1.12,
        k % 2 == 0 ? mixHex(base, 0xffffff, 0.4) : mixHex(base, accent, 0.55), 0.45, 0.07)
    }
    dot(cx + r * 0.3 * sin(a), cy + r * 0.1, r * 0.3, 0xffffff, 0.35, 0.5)
  case .rocky:
    for (dx, dy, s) in [
      (-0.3, 0.25, 0.22), (0.25, -0.2, 0.16), (0.36, 0.34, 0.1), (-0.15, -0.4, 0.13),
      (-0.52, -0.05, 0.09),
    ] as [(CGFloat, CGFloat, CGFloat)] {
      dot(cx + dx * r, cy + dy * r, s * r, mixHex(base, 0x000000, 0.35), 0.45)
      dot(
        cx + dx * r + 0.05 * r, cy + dy * r + 0.06 * r, s * r * 0.72,
        mixHex(base, 0xffffff, 0.3), 0.35)
    }
  case .continents:
    let land = mixHex(0x45b86e, accent, 0.12)
    let warm = mixHex(0xe8c36a, accent, 0.10)
    let ice = 0xf2f6ff
    let blobs: [(CGFloat, CGFloat, CGFloat, Int)] = [
      (-1.15, 0.36, 0.26, 0), (-0.96, 0.12, 0.18, 0), (-0.84, 0.44, 0.15, 0),
      (-1.30, 0.50, 0.14, 0), (-1.04, -0.08, 0.10, 0),
      (-0.72, -0.28, 0.17, 0), (-0.60, -0.52, 0.12, 1), (-0.80, -0.46, 0.10, 1),
      (-0.66, -0.72, 0.07, 0),
      (0.05, 0.44, 0.12, 0), (0.24, 0.32, 0.15, 0), (-0.08, 0.58, 0.09, 0),
      (0.14, -0.08, 0.23, 1), (0.28, -0.36, 0.16, 1), (0.02, -0.30, 0.13, 0),
      (0.34, 0.08, 0.11, 1),
      (0.78, 0.40, 0.31, 0), (1.05, 0.16, 0.22, 0), (0.60, 0.10, 0.17, 1),
      (1.30, 0.46, 0.16, 0), (0.92, -0.08, 0.10, 0),
      (1.74, -0.44, 0.19, 1), (1.90, -0.54, 0.11, 1),
      (-0.72, 0.74, 0.15, 2),
    ]
    for (lon, lat, size, kind) in blobs {
      let angle = lon + a
      let front = cos(angle)
      guard front > 0.04 else { continue }
      let depth = 0.35 + 0.65 * front
      let color = kind == 1 ? warm : kind == 2 ? ice : land
      let px = cx + r * 0.9 * sin(angle), py = cy + r * 0.72 * lat
      let pr = size * r * depth
      dot(px, py, pr, color, 0.94, 0.82)
      dot(px - pr * 0.2, py + pr * 0.16, pr * 0.55, mixHex(land, 0xffffff, 0.35), 0.5, 0.8)
    }
    let cloudSpin = a * 1.3 + 0.8
    for (lon, lat, size) in [
      (CGFloat(-0.4), CGFloat(0.55), CGFloat(0.5)), (CGFloat(0.6), CGFloat(-0.35), CGFloat(0.55)),
      (CGFloat(1.5), CGFloat(0.15), CGFloat(0.45)), (CGFloat(-1.5), CGFloat(-0.5), CGFloat(0.4)),
      (CGFloat(2.2), CGFloat(0.62), CGFloat(0.38)),
    ] as [(CGFloat, CGFloat, CGFloat)] {
      let angle = lon + cloudSpin
      let front = cos(angle)
      guard front > 0.08 else { continue }
      dot(cx + r * 0.9 * sin(angle), cy + r * 0.68 * lat, size * r * front, 0xffffff, 0.34, 0.18)
    }
  }
  dot(cx - r * 0.60, cy - r * 0.50, r * 0.96, 0x060418, 0.5)
  dot(cx + r * 0.34, cy + r * 0.40, r * 0.13, 0xffffff, 0.4)
  ctx.restoreGState()
  let rim = NSBezierPath()
  rim.appendArc(withCenter: pt(cx, cy), radius: r + 0.5, startAngle: -55, endAngle: 70)
  ink(mixHex(accent, 0xffffff, 0.3), 0.55).setStroke()
  rim.lineWidth = 0.9
  rim.stroke()
  if ring { ringPass(cx, cy, r, accent, front: true) }
}
