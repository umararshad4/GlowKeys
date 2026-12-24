import AppKit

extension Flight {
  func skyFill(_ top: Int, _ mid: Int, _ bottom: Int) {
    let gradient = NSGradient(colors: [ink(top), ink(mid), ink(bottom)])
    gradient?.draw(in: NSMakeRect(0, 0, bounds.width, 30), angle: 90)
  }

  func jungle(_ w: CGFloat, _ t: CGFloat) {
    let ctx = NSGraphicsContext.current!.cgContext
    skyFill(mixHex(sky, 0x11553a, 0.55), mixHex(sky, 0x072a22, 0.75), 0x02120e)
    // Slanted canopy light
    for k in 0..<3 {
      let j = CGFloat(k)
      let x = w * (0.18 + 0.27 * j) + sin(t * 0.35 + j * 1.7) * 22
      let alpha = 0.045 + 0.02 * sin(t * 0.6 + j * 2.1)
      poly(accent, [pt(x, 30), pt(x + 13, 30), pt(x + 2, 0), pt(x - 14, 0)], alpha)
    }
    // Far undergrowth
    let far = mixHex(sky, 0x0a3a2a, 0.72)
    var x: CGFloat = -30 + wrapAround(t * 2.5, 46)
    while x < w + 50 {
      let h = 9 + 4.5 * sin(x * 0.11 + 0.5)
      dot(x, h * 0.28, 25, far, 0.85, 0.55)
      x += 46
    }
    // Hanging vines with swaying leaves
    let count = 7
    for k in 0..<count {
      let j = CGFloat(k)
      let spacing = (w + 80) / 6
      let bx = wrapAround(j * spacing * 1.13 + 35 - t * (4 + CGFloat(k % 3) * 2), w + 80) - 40
      let length = 12 + 4.5 * sin(j * 2.1 + 0.7) + 1.4 * sin(t * 0.8 + j)
      let sway = 2.2 + 1.1 * sin(j * 1.3)
      var pts = [P]()
      for step in 0...14 {
        let u = CGFloat(step) / 14
        pts.append(
          pt(bx + sin(u * 2.6 + t * 0.9 + j * 1.4) * sway * u, 31 - u * length))
      }
      line(mixHex(sky, 0x1c5a3c, 0.62), 0.9, 1.05, pts)
      for (i, p) in pts.enumerated() where i > 1 && i % 2 == 0 {
        let side: CGFloat = (i / 2) % 2 == 0 ? 1 : -1
        let s = 2.35 - CGFloat(i) * 0.07
        let leaf =
          i % 4 == 0
          ? mixHex(accent, 0x1f8f5a, 0.5) : mixHex(sky, 0x2e9b63, 0.62)
        poly(
          leaf,
          [
            pt(p.x, p.y), pt(p.x + side * s * 1.9, p.y - s * 0.5),
            pt(p.x + side * s * 2.6, p.y - s * 1.6), pt(p.x + side * s * 0.6, p.y - s * 1.2),
          ], 0.94)
        poly(
          mixHex(leaf, accent, 0.28),
          [
            pt(p.x, p.y), pt(p.x + side * s * 1.9, p.y - s * 0.5),
            pt(p.x + side * s * 0.6, p.y - s * 1.2),
          ], 0.55)
      }
    }
    // Fern clusters along the floor
    for k in 0..<6 {
      let j = CGFloat(k)
      let cx = wrapAround(j * 121 + 40 - t * 6, w + 150) - 75
      let base = mixHex(sky, 0x0d4630, 0.68)
      let tip = mixHex(accent, 0x1e8a57, 0.62)
      for f in -3...3 {
        let fj = CGFloat(f)
        let length = 10.5 + 3.5 * cos(fj * 0.62) + 1.2 * sin(t * 1.1 + j + fj * 0.4)
        let angle = 1.02 + fj * 0.25 + 0.06 * sin(t * 0.9 + j + fj)
        var spine = [P]()
        for s in 0...8 {
          let u = CGFloat(s) / 8
          let px = cx + cos(angle) * length * u + sin(u * 3 + t * 0.8 + fj) * 0.9 * u
          let py = 0.4 + sin(angle) * length * u
          spine.append(pt(px, py))
          dot(px, py, 1.95 * (1 - u) + 0.35, mixHex(base, tip, u * u), 0.95, 0.55)
        }
        line(mixHex(tip, 0xffffff, 0.2), 0.4, 0.5, spine)
      }
      // Dark foreground mound anchors each fern
      dot(cx, -1.5, 17, mixHex(sky, 0x03150f, 0.82), 0.95, 0.42)
    }
    // Fireflies and drifting pollen
    for i in 0..<(density * 12) {
      let j = CGFloat(i)
      let px = wrapAround(j * 61.7 + sin(t * 0.3 + j) * 18 + t * (3 + CGFloat(i % 3)), w + 20) - 10
      let py = 3 + wrapAround(j * 17.3 + t * (1.2 + CGFloat(i % 4) * 0.35), 25)
      let a = 0.3 + 0.5 * (0.5 + 0.5 * sin(t * 2 + j * 3.1))
      dot(px, py, 2.6, accent, 0.14 * a)
      dot(px, py, 1.0, mixHex(accent, 0xffffff, 0.4), a)
    }
    _ = ctx
  }

  func desert(_ w: CGFloat, _ t: CGFloat) {
    skyFill(mixHex(sky, 0x2a1238, 0.25), mixHex(sky, accent, 0.30), mixHex(sky, 0x160b26, 0.65))
    for i in 0..<(density * 8) {
      let j = CGFloat(i)
      let x = wrapAround(j * 151.3 + 11 - t * 0.8, w + 20) - 10
      let y = 17.5 + (j * 7.3).truncatingRemainder(dividingBy: 11.5)
      let tw = 0.5 + 0.5 * sin(t * 1.7 + j * 2.3)
      dot(x, y, 0.45, 0xfff0cf, 0.22 + 0.3 * tw)
    }
    let sunX = w * 0.68 + sin(t * 0.12) * 10
    let sunY: CGFloat = 18.5
    dot(sunX, sunY, 13.5, mixHex(accent, 0xffffff, 0.35), 0.12)
    dot(sunX, sunY, 9.5, mixHex(accent, 0xfff1c9, 0.5), 0.22)
    dot(sunX, sunY, 6.4, mixHex(accent, 0xfff6dc, 0.62), 0.96)
    dot(sunX - 1.1, sunY + 0.9, 4.0, 0xfff9e6, 0.45)
    for k in 0..<4 {
      let j = CGFloat(k)
      let speed = 1.5 + j * 3.4
      let base = 11.8 - j * 2.55
      let amp = 2.2 + j * 0.5
      let k1 = 0.016 + j * 0.004, k2 = 0.043 + j * 0.008
      let shift = t * speed
      let shade = mixHex(mixHex(sky, accent, 0.36), 0x120a22, 0.22 + j * 0.2)
      let rim = mixHex(shade, accent, 0.62)
      func duneY(_ phase: CGFloat) -> CGFloat {
        base + amp * sin(phase * k1 + j * 1.3) + amp * 0.45 * sin(phase * k2 + j * 2.4)
          + 0.3 * sin(phase * 0.13 + t + j)
      }
      var crest = [P]()
      let path = NSBezierPath()
      path.move(to: pt(-2, -1))
      for px in stride(from: CGFloat(-2), through: w + 4, by: 4) {
        let y = duneY(px + shift)
        crest.append(pt(px, y))
        path.line(to: pt(px, y))
      }
      path.line(to: pt(w + 4, -1))
      path.close()
      ink(shade, 0.98).setFill()
      path.fill()
      line(rim, 0.5, 0.8, crest)
      if k == 1 {
        let body = mixHex(sky, 0x17382b, 0.62)
        for n in 0..<3 {
          let phase = (CGFloat(n) * 2.3 + 0.8) * 41
          let cx = wrapAround(phase - shift, w + 70) - 35
          cactus(cx, duneY(cx + shift), 0.88, body, rim)
        }
      }
    }
    // Wind-blown sand
    for i in 0..<(density * 10) {
      let j = CGFloat(i)
      let x = wrapAround(j * 47.3 + t * (26 + CGFloat(i % 5) * 9), w + 40) - 20
      let y = 2 + (j * 7.9).truncatingRemainder(dividingBy: 13) + 0.9 * sin(t * 2 + j)
      let length = 3 + CGFloat(i % 3) * 2
      dot(
        x, y, length, mixHex(accent, 0xfff2d0, 0.5), 0.18 + 0.12 * sin(t * 3 + j), 0.16)
    }
  }

  private func cactus(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ c: Int, _ rim: Int) {
    dot(x, y + 3.5 * s, 1.1 * s, c, 1, 3.1)
    dot(x - 1.3 * s, y + 3.1 * s, 1.15 * s, c, 1, 0.42)
    dot(x - 2.3 * s, y + 4.0 * s, 0.78 * s, c, 1, 1.7)
    dot(x + 1.25 * s, y + 3.7 * s, 1.05 * s, c, 1, 0.42)
    dot(x + 2.1 * s, y + 4.6 * s, 0.72 * s, c, 1, 1.9)
    dot(x - 0.45 * s, y + 6.6 * s, 0.32 * s, rim, 0.5)
  }

  func earth(_ w: CGFloat, _ t: CGFloat) {
    skyFill(mixHex(sky, 0x0a1338, 0.3), mixHex(sky, 0x080b26, 0.68), 0x02030d)
    for i in 0..<(density * 22) {
      let j = CGFloat(i)
      let x = wrapAround(j * 113.7 + 17 - t * (1.4 + CGFloat(i % 4) * 0.5), w + 20) - 10
      let y = 2 + (j * 9.7).truncatingRemainder(dividingBy: 27)
      let tw = 0.5 + 0.5 * sin(t * 2 + j * 1.7)
      dot(x, y, i % 9 == 0 ? 0.75 : 0.4, 0xbcfaff, 0.35 + 0.45 * tw)
      if i % 14 == 0 {
        dot(x, y, 1.7, 0x88ddff, 0.6, 0.14)
        dot(x, y, 0.25, 0xffffff, 0.8, 6)
      }
    }
    for k in 0..<3 {
      let j = CGFloat(k)
      dot(
        wrapAround(j * w / 3 + 80 - t * 1.5, w + 120) - 60, 20 - j * 6, 26,
        mixHex(accent, 0x7a4dff, 0.5), 0.06)
    }
    let cx = w * 0.6 + sin(t * 0.21) * 18
    let cy: CGFloat = 15 + sin(t * 0.5) * 0.9
    let moonAngle = t * 0.85 + 0.7
    let mx = cx + cos(moonAngle) * 23, my = cy + 5.2 * sin(moonAngle) + 1
    func moon() {
      dot(mx, my, 2.6, accent, 0.16)
      dot(mx, my, 1.7, 0xd8d5ea, 1)
      dot(mx - 0.5, my - 0.4, 1.3, 0x8f8bb3, 0.55)
      dot(mx + 0.5, my + 0.6, 0.5, 0xffffff, 0.7)
    }
    if sin(moonAngle) < 0 { moon() }
    let drift = wrapAround(60 - t * 2.2, w + 80) - 40
    planet(
      drift, 8.5 + sin(t * 0.4) * 1.2, 2.6, mixHex(0xff8a5c, accent, 0.2), accent, .rocky,
      spin: t * 0.5)
    planet(cx, cy, 12.2, 0x1f6fd6, accent, .continents, spin: t * 0.32)
    if sin(moonAngle) >= 0 { moon() }
  }

  func planetsScene(_ w: CGFloat, _ t: CGFloat) {
    for i in 0..<(density * 6) {
      let j = CGFloat(i)
      let x = wrapAround(j * 53.1 + 20 - t * (3 + CGFloat(i % 4)), w + 30) - 15
      let y = 4 + (j * 11.7).truncatingRemainder(dividingBy: 23) + 0.6 * sin(t * 0.7 + j)
      dot(x, y, 0.9, mixHex(accent, 0xffffff, 0.3), 0.4 + 0.2 * sin(t + j))
    }
    let hx = w * 0.3 + sin(t * 0.19) * 14
    let hy: CGFloat = 15 + sin(t * 0.45) * 0.8
    let hr: CGFloat = 10.4
    let moonAngle = t * 0.7 + 0.4
    let nx = hx + cos(moonAngle) * (hr * 1.62), ny = hy + sin(moonAngle) * (hr * 0.62)
    func heroMoon() {
      dot(nx, ny, 2.1, accent, 0.2)
      dot(nx, ny, 1.35, mixHex(accent, 0xffffff, 0.55), 1)
    }
    if sin(moonAngle) < 0 { heroMoon() }
    planet(hx, hy, hr, mixHex(accent, 0x4a2f7a, 0.28), accent, .bands, spin: t * 0.9, ring: true)
    if sin(moonAngle) >= 0 { heroMoon() }
    let gx = w * 0.77 + sin(t * 0.23 + 2) * 12
    let gy: CGFloat = 19.2 + sin(t * 0.6 + 1) * 1.1
    planet(gx, gy, 6.3, mixHex(accent, 0x2e5bff, 0.5), accent, .ice, spin: t * 0.6)
    let rx = w * 0.54 + sin(t * 0.31 + 0.5) * 26
    let ry: CGFloat = 8.2 + sin(t * 0.8 + 2.4) * 1.4
    planet(rx, ry, 3.0, mixHex(accent, 0xff8f6b, 0.45), accent, .rocky, spin: t * 0.5)
    let u = ((t + 1.5).truncatingRemainder(dividingBy: 7)) / 7
    if u < 0.6 {
      let v = u / 0.6
      let px = w * (1.05 - 1.15 * v), py = 28 - 18 * v
      let fade = sin(v * .pi)
      for n in 0..<16 {
        let k = CGFloat(n)
        dot(
          px + k * 1.9, py + k * 0.95, 1.5 - k * 0.085, accent, (1 - k / 16) * 0.65 * fade,
          0.8)
      }
      dot(px, py, 1.3, 0xffffff, fade)
    }
  }
}
