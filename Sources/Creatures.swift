import AppKit

extension Flight {
  /// Route for every scene that is not the original dragon. Keeps the dragon's own art untouched.
  func drawCreature(_ w: CGFloat, _ t: CGFloat) {
    let x = position()
    let forward = aim.map { $0 >= launch } ?? (sin(t * 0.48) >= 0)
    let dir: CGFloat = forward ? 1 : -1
    let power = crowned ? burst(kingUntil - time) : 0
    switch scene {
    case .phoenix: phoenixBackdrop(w, t)
    case .whale: whaleBackdrop(w, t)
    case .jellyfish: jellyBackdrop(w, t)
    default: break
    }
    if crowned { drawBadge(w, x, dir) }
    let tr = NSAffineTransform()
    switch scene {
    case .phoenix:
      tr.translateX(by: x, yBy: 13.2 + 1.9 * sin(t * 1.6))
      tr.scaleX(by: dir, yBy: 1)
      tr.concat()
      drawPhoenix(t, power: power)
    case .whale:
      tr.translateX(by: x + 3, yBy: 14.4 + 2.0 * sin(t * 1.15))
      tr.scaleX(by: dir, yBy: 1)
      tr.concat()
      drawWhale(t, power: power)
    case .jellyfish:
      tr.translateX(by: x, yBy: 18.2 + 1.5 * sin(t * 2.35 - 0.9) + 0.8 * sin(t * 1.25))
      if dir < 0 { tr.scaleX(by: -1, yBy: 1) }
      tr.concat()
      drawJellyfish(t, power: power)
    default: break
    }
    targetRipple()
  }

  func badgeLeft(_ w: CGFloat, _ x: CGFloat, _ dir: CGFloat) -> CGFloat {
    let raw: CGFloat
    switch scene {
    case .phoenix: raw = dir > 0 ? x - 98 : x + 54
    case .whale: raw = dir > 0 ? x - 102 : x + 48
    case .jellyfish: raw = dir > 0 ? x + 20 : x - 66
    default: raw = dir > 0 ? x - 87 : x + 40
    }
    return max(1, min(w - 48, raw))
  }

  func drawBadge(_ w: CGFloat, _ x: CGFloat, _ dir: CGFloat) {
    let left = badgeLeft(w, x, dir)
    let box = NSBezierPath(roundedRect: NSMakeRect(left, 10, 46, 16), xRadius: 5, yRadius: 5)
    ink(0x201234).setFill()
    box.fill()
    ink(0xffcd54).setStroke()
    box.lineWidth = 0.85
    box.stroke()
    poly(
      0xffcb45,
      [
        pt(left + 4, 21), pt(left + 7, 18), pt(left + 9, 22), pt(left + 11, 18),
        pt(left + 14, 21), pt(left + 13, 15), pt(left + 5, 15),
      ])
    let label = NSAttributedString(
      string: badge,
      attributes: [
        .font: NSFont.systemFont(ofSize: 10, weight: .heavy), .foregroundColor: ink(0xffdf7c),
      ])
    NSGraphicsContext.saveGraphicsState()
    let fit = NSAffineTransform()
    fit.translateX(by: left + 16, yBy: 18 - label.size().height / 2)
    fit.scaleX(by: min(1, 28 / max(1, label.size().width)), yBy: 1)
    fit.concat()
    label.draw(at: .zero)
    NSGraphicsContext.restoreGraphicsState()
  }

  // MARK: - Phoenix

  func phoenixBackdrop(_ w: CGFloat, _ t: CGFloat) {
    let glow = accent
    let sunX = w * 0.72 + sin(t * 0.15) * 10
    dot(sunX, 1.5, 36, mixHex(glow, 0xff7a2e, 0.5), 0.09)
    dot(sunX, 1.5, 21, mixHex(glow, 0xffb347, 0.5), 0.12)
    for k in 0..<4 {
      let j = CGFloat(k)
      let cx = wrapAround(j * 173 + 60 - t * (2.2 + j * 0.5), w + 120) - 60
      let cy = 5.5 + j * 2.2 + sin(t * 0.4 + j) * 0.6
      dot(cx, cy, 20 + j * 3, mixHex(sky, glow, 0.4), 0.10, 0.28)
      dot(cx + 12, cy + 1.2, 13, mixHex(sky, 0xff8f4d, 0.4), 0.12, 0.3)
    }
    for i in 0..<(density * 8) {
      let j = CGFloat(i)
      let ex = wrapAround(j * 71.3 + 20 + sin(t * 0.5 + j * 2) * 12, w + 20) - 10
      let ey = wrapAround(j * 9.7 + t * (2.4 + CGFloat(i % 4) * 0.8), 32) - 1
      let a = 0.25 + 0.45 * (0.5 + 0.5 * sin(t * 2.4 + j * 1.9))
      dot(ex, ey, 1.8, glow, 0.18 * a)
      dot(ex, ey, 0.75, mixHex(glow, 0xffd27a, 0.55), a)
    }
  }

  func drawPhoenix(_ t: CGFloat, power: CGFloat) {
    let accentC = accent
    let body = bodyTint ?? 0xFFB43A
    let wing = wingTint ?? 0xFF5B2E
    let flame = flameTint ?? 0xFF3A1C
    let bodyLite = mixHex(body, 0xFFF3C4, 0.58)
    let bodyDark = mixHex(body, 0x7A1E0F, 0.42)
    let wingLite = mixHex(wing, 0xFFC15C, 0.42)
    let gold = 0xFFE08A

    // Ember trail streaming behind the tail
    let trailCount = 12 + Int(power * 12) + density * 2
    for i in 0..<trailCount {
      let j = CGFloat(i)
      let u = wrapAround(j / CGFloat(trailCount) + t * (0.42 + 0.12 * CGFloat(i % 3)), 1)
      let tx = -34 - u * (52 + 16 * CGFloat(i % 4))
      let ty =
        sin(j * 2.7 + t * 2.2) * (2.2 + u * 4.5) + u * (3 + 5 * sin(j * 1.3)) - 2
        + power * u * 3
      let r = (1 - u) * (1.5 + 0.9 * sin(j)) + 0.35
      let c = i % 3 == 0 ? accentC : i % 3 == 1 ? bodyLite : mixHex(wing, 0xFFC24D, 0.5)
      dot(tx, ty, r * 2.6, flame, 0.08)
      dot(tx, ty, r, c, (1 - u) * 0.85)
    }

    // Tail plumes: six long ribbons that flare during the reaction
    for k in 0..<6 {
      let j = CGFloat(k)
      let spread: CGFloat = 5.2 - j * 2.05
      let len = 31 + 5 * sin(j * 1.9 + 0.6) + 5.5 * power
      let wave = 4.6 + 1.8 * power
      let tip = k % 2 == 0 ? bodyLite : accentC
      var last = pt(-11, 0)
      for s in 0...26 {
        let u = CGFloat(s) / 26
        let px = -11 - u * len
        let py =
          j * 0.35 - 1 + sin(u * 5.2 - t * 6.2 + j * 0.85) * u * wave
          + u * spread * (1 + 0.55 * power) * 0.72 + sin(u * 2.2 + j) * 1.2
        let r = 2.15 * (1 - u) + 0.55
        let c = u < 0.38 ? flame : u < 0.72 ? wing : tip
        if s % 3 == 0 { dot(px, py, r * 2.2, c, 0.10) }
        dot(px, py, r, c, 0.96, 0.85)
        last = pt(px, py)
      }
      dot(last.x, last.y, 1.5, mixHex(tip, 0xffffff, 0.35), 0.5)
    }

    // Far wing, then body, then the near wing
    let lift = 0.5 + 0.5 * sin(t * 7.0)
    let beat = lift + (0.9 - lift) * 0.45 * power
    let flap = -0.95 + 2.05 * beat
    wingFan(origin: pt(1.5, 3.2), bone: flap + 0.12, length: 20 + 4 * power,
            color: mixHex(wing, 0x4a0f20, 0.4), edge: mixHex(wing, wingLite, 0.4),
            alpha: 0.88, power: power)

    dot(-10, 0.2, 5.6, bodyDark, 0.9, 0.62)
    dot(-4, 0.2, 7.4, body, 1, 0.78)
    dot(2, 0, 9.2, body, 1, 0.82)
    dot(0.5, -1.7, 8.2, bodyLite, 0.55, 0.52)
    dot(3.5, 2.4, 7.4, bodyDark, 0.32, 0.5)
    for s in 0...6 {
      let u = CGFloat(s) / 6
      dot(5 + u * 10, 1 + u * 3.5 + sin(t * 4) * 0.3 * u, 4.7 - u * 1.2,
          mixHex(body, bodyLite, u * 0.5), 1, 0.82)
    }
    dot(16.6, 5.2, 3.55, body, 1, 0.9)
    dot(15.6, 4.5, 2.7, bodyLite, 0.5, 0.7)
    for k in 0..<3 {
      let j = CGFloat(k)
      let len = 9.5 + 2.5 * power - j * 1.2
      var last = pt(15.4, 8)
      for s in 0...7 {
        let u = CGFloat(s) / 7
        let px = 15.4 - u * len * (0.9 - 0.1 * j)
        let py =
          8.0 + j * 0.9 + u * (3.4 + j * 1.3 + 1.6 * power)
          + sin(u * 3 - t * 7 + j) * 1.1 * u
        dot(px, py, (1.75 - u * 0.95) * (1 - j * 0.12), j == 1 ? bodyLite : k == 2 ? accentC : wing,
            0.95, 0.8)
        last = pt(px, py)
      }
      dot(last.x, last.y, 0.9, gold, 0.7)
    }
    poly(mixHex(gold, 0xffffff, 0.25), [pt(19.3, 6.5), pt(26.6, 5.0), pt(19.6, 4.3)])
    poly(mixHex(body, 0x7A1E0F, 0.35), [pt(19.5, 4.5), pt(24.4, 4.6), pt(19.8, 3.7)], 0.9)
    dot(17.9, 6.2, 1.15, 0x1B1026)
    dot(18.35, 6.6, 0.42, 0xffffff)
    for dx: CGFloat in [-2.5, 2.5] {
      poly(mixHex(gold, 0x9a4a1a, 0.45),
           [pt(dx - 1.1, -4.2), pt(dx + 1.2, -4.3), pt(dx + 0.5, -7.2), pt(dx - 0.6, -6.4)])
    }

    wingFan(origin: pt(3.2, 2.4), bone: flap, length: 24.5 + 5 * power,
            color: wing, edge: wingLite, alpha: 1, power: power)

    if power > 0.01 {
      ringStroke(mixHex(bodyLite, accentC, 0.4), 0.5 * power, 1.1, 0, 0,
                 26 + 12 * (1 - power), 15 + 6 * (1 - power))
      for i in 0..<14 {
        let j = CGFloat(i)
        let a = j * 2.399 + t * 2
        let rr = 16 + 15 * (1 - power) + 3 * sin(j * 3)
        dot(cos(a) * rr, sin(a) * rr * 0.6, 1.3 * power + 0.3,
            i % 2 == 0 ? gold : accentC, 0.9 * power)
      }
    }
  }

  /// Fan of feathers radiating from the shoulder. Inner feathers point back, outer ones follow the arm.
  func wingFan(origin o: P, bone: CGFloat, length L: CGFloat, color: Int, edge: Int,
               alpha: CGFloat, power: CGFloat) {
    let target = bone < 0 ? bone + 2 * .pi : bone
    let tx = o.x + cos(bone) * L, ty = o.y + sin(bone) * L
    var outline = [P]()
    for k in 0...6 {
      let u = CGFloat(k) / 6
      outline.append(pt(o.x + cos(bone) * L * u, o.y + sin(bone) * L * u))
    }
    for k in stride(from: 6, through: 0, by: -1) {
      let u = CGFloat(k) / 6
      let f = .pi + u * (target - .pi)
      let len = L * (0.46 + 0.46 * u)
      let bx = o.x + (tx - o.x) * (0.14 + 0.8 * u), by = o.y + (ty - o.y) * (0.14 + 0.8 * u)
      outline.append(pt(bx + cos(f + 0.34) * len, by + sin(f + 0.34) * len))
    }
    poly(mixHex(color, 0x000000, 0.2), outline, 0.9 * alpha)
    for k in 0...6 {
      let u = CGFloat(k) / 6
      let f = .pi + u * (target - .pi)
      let len = L * (0.5 + 0.6 * u) * (1 + 0.12 * power)
      let bx = o.x + (tx - o.x) * (0.14 + 0.8 * u), by = o.y + (ty - o.y) * (0.14 + 0.8 * u)
      let curl: CGFloat = 0.2 * (u - 0.3)
      var last = pt(bx, by)
      for s in 0...7 {
        let v = CGFloat(s) / 7
        let a = f + curl * v
        let px = bx + cos(a) * len * v, py = by + sin(a) * len * v
        let r = (2.25 - 1.4 * v) * (1 - 0.22 * u)
        dot(px, py, r, k == 6 ? mixHex(color, edge, 0.35) : color, 0.96 * alpha, 0.82)
        if k == 6 || (k == 5 && s % 2 == 0) { dot(px, py, r * 0.55, edge, 0.75 * alpha) }
        last = pt(px, py)
      }
      dot(last.x, last.y, 0.85, edge, 0.85 * alpha)
    }
    var lead = [P]()
    for s in 0...6 {
      let u = CGFloat(s) / 6
      lead.append(pt(o.x + cos(bone) * L * u, o.y + sin(bone) * L * u))
    }
    line(edge, 0.85 * alpha, 1.35, lead)
  }

  // MARK: - Cosmic whale

  func whaleBackdrop(_ w: CGFloat, _ t: CGFloat) {
    dot(wrapAround(120 + t * 2.0, w + 160) - 80, 19, 30, mixHex(accent, 0x7b4dff, 0.55), 0.10)
    dot(wrapAround(430 + t * 1.2, w + 160) - 80, 9, 24, mixHex(accent, 0xff7ad9, 0.5), 0.08)
    let px = wrapAround(90 + t * 2.4, w + 90) - 45
    planet(px, 8.6 + sin(t * 0.4) * 1.0, 3.3, mixHex(0xb08cff, accent, 0.3), accent, .bands,
           spin: t * 0.6, ring: true)
    dot(w * 0.5, -1, w * 0.55, accent, 0.05, 0.3)
    for i in 0..<(density * 4) {
      let j = CGFloat(i)
      let bx = wrapAround(j * 97.3 + 30 + sin(t * 0.6 + j) * 8, w + 20) - 10
      let by = wrapAround(j * 13.7 + t * (3.2 + CGFloat(i % 3) * 1.1), 32) - 1
      let r = 0.8 + CGFloat(i % 3) * 0.45
      ringStroke(accent, 0.45, 0.6, bx, by, r, r)
      dot(bx - r * 0.3, by + r * 0.3, r * 0.25, 0xffffff, 0.7)
    }
  }

  func drawWhale(_ t: CGFloat, power: CGFloat) {
    let body = bodyTint ?? 0x2E4BD8
    let finC = wingTint ?? 0x6F8DFF
    let glow = flameTint ?? 0x9FE6FF
    let bodyDark = mixHex(body, 0x0B0F3A, 0.45)
    let pump = sin(t * 2.15)
    let tailSwing = 0.7 * pump

    // Fluke
    let tailRoot = pt(-24.2, 0.3 + 0.5 * sin(t * 2.15 - 0.4))
    let fa = 0.34 * pump
    let up = turn(-9.2, 8.8, fa), down = turn(-8.4, -7.6, fa)
    poly(body, [
      pt(tailRoot.x + 2, tailRoot.y), pt(tailRoot.x + up.x, tailRoot.y + up.y),
      pt(tailRoot.x + up.x * 1.1, tailRoot.y + up.y * 0.72 - 0.4), pt(tailRoot.x - 1.6, tailRoot.y + 0.5),
    ])
    poly(mixHex(body, 0xffffff, 0.18), [
      pt(tailRoot.x + 2, tailRoot.y), pt(tailRoot.x + down.x, tailRoot.y + down.y),
      pt(tailRoot.x + down.x * 1.04, tailRoot.y + down.y * 0.7 + 0.4), pt(tailRoot.x - 1.2, tailRoot.y - 0.2),
    ])
    dot(tailRoot.x + up.x, tailRoot.y + up.y, 1.5, mixHex(body, 0xffffff, 0.28), 0.9, 0.7)
    dot(tailRoot.x + down.x, tailRoot.y + down.y, 1.5, body, 0.95, 0.7)

    // Body outline with a gentle tail flick
    var outline = [P]()
    for s in 0...44 {
      let th = CGFloat(s) / 44 * 2 * .pi
      let px = 25.5 * cos(th)
      let py = sin(th) * (7.4 + 1.9 * cos(th)) + tailSwing * max(0, -cos(th))
      outline.append(pt(px, py))
    }
    poly(body, outline)

    // Lighter belly
    var lower = [P]()
    for s in 0...22 {
      let th = .pi + CGFloat(s) / 22 * .pi
      lower.append(pt(1.6 + 22.2 * cos(th), -1.1 + sin(th) * (4.9 + 0.9 * cos(th))))
    }
    poly(mixHex(body, glow, 0.42), lower, 0.82)

    // Gill grooves and smile
    for k in 0..<3 {
      let j = CGFloat(k)
      var pts = [P]()
      for s in 0...4 {
        let u = CGFloat(s) / 4
        pts.append(pt(10.5 - j * 1.7 - u * 1.1, -0.6 - u * 3.4))
      }
      line(bodyDark, 0.5, 0.6, pts)
    }
    var smile = [P]()
    for s in 0...5 {
      let u = CGFloat(s) / 5
      smile.append(pt(25.2 - u * 8.2, -1.2 - sin(u * .pi) * 1.3 - u * 0.3))
    }
    line(bodyDark, 0.75, 0.7, smile)

    // Eye
    dot(16.2, 1.0, 1.4, 0x0A0E2E)
    dot(16.65, 1.4, 0.5, 0xffffff)
    dot(15.6, 0.45, 0.35, 0x9FD8FF, 0.7)

    // Dorsal fin
    poly(bodyDark, [pt(-10.5, 6.2), pt(-6.4, 10.2 + 0.5 * pump), pt(-0.8, 6.7)])
    poly(finC, [pt(-9.2, 6.4), pt(-6.4, 9.3 + 0.4 * pump), pt(-2.6, 6.7)], 0.55)

    // Pectoral fin, sculling slowly
    let finA = -2.05 + 0.24 * sin(t * 2.15 - 0.9) + 0.2 * power
    var last = pt(5.5, -4.2)
    for s in 0...8 {
      let u = CGFloat(s) / 8
      let a = finA + 0.35 * u
      let px = 5.5 + cos(a) * 9.6 * u, py = -4.0 + sin(a) * 9.6 * u
      dot(px, py, 2.6 - 1.8 * u, s % 3 == 0 ? mixHex(finC, glow, 0.5) : finC, 0.95, 0.85)
      last = pt(px, py)
    }
    dot(last.x, last.y, 0.8, glow, 0.8)

    // Star markings on the back
    let stars: [(CGFloat, CGFloat, CGFloat)] = [
      (14, 3.7, 0.55), (9, 5.0, 0.7), (2, 5.5, 0.5), (-4.5, 5.1, 0.65), (-11, 4.2, 0.5),
      (6, 2.2, 0.4), (-1, 3.1, 0.45), (18, 2.4, 0.35), (-16.5, 2.4, 0.4), (11.5, 1.9, 0.3),
    ]
    for (i, star) in stars.enumerated() {
      let twinkle = 0.45 + 0.5 * sin(t * 3 + CGFloat(i) * 1.7)
      dot(star.0, star.1, star.2 * 2.4, i % 3 == 0 ? accent : glow, 0.16 * twinkle)
      dot(star.0, star.1, star.2, i % 2 == 0 ? 0xffffff : glow, 0.5 + 0.45 * twinkle)
    }

    // Spout: gentle periodic puffs, big when tapped
    let ambient = pow(max(0, sin(t * 0.8 - 0.4)), 5)
    let spout = max(ambient * 0.8, power)
    if spout > 0.02 {
      for i in 0..<18 {
        let j = CGFloat(i)
        let u = wrapAround(j / 18 + t * 0.85, 1)
        let side: CGFloat = j.truncatingRemainder(dividingBy: 2) == 0 ? 1 : -1
        let spread = (0.25 + 0.75 * sin(j * 2.3)) * side
        let px = 10.5 + spread * u * 9.8 * (0.45 + 0.55 * spout)
        let py = 6.6 + u * 12.8 * (0.4 + 0.6 * spout) - u * u * 6.8 * (1 - 0.35 * spout)
        let r = (1 - u) * 1.5 * (0.5 + 0.5 * spout) + 0.25
        dot(px, py, r * 2.5, glow, 0.14 * spout)
        let color = j.truncatingRemainder(dividingBy: 3) == 0 ? 0xffffff : (i < 9 ? glow : accent)
        dot(px, py, r, color, 0.92 * spout)
      }
    }
    if power > 0.01 {
      ringStroke(glow, 0.5 * power, 1.1, 2, 0, 31 + 12 * (1 - power), 16 + 5 * (1 - power))
    }
  }

  // MARK: - Neon jellyfish

  func jellyBackdrop(_ w: CGFloat, _ t: CGFloat) {
    for k in 0..<3 {
      let j = CGFloat(k)
      let x = w * (0.2 + 0.3 * j) + sin(t * 0.25 + j * 1.9) * 20
      poly(accent, [pt(x, 30), pt(x + 16, 30), pt(x + 26, 0), pt(x + 6, 0)],
           0.035 + 0.015 * sin(t * 0.5 + j))
    }
    for k in 0..<2 {
      let j = CGFloat(k)
      let jx = wrapAround(j * w * 0.53 + 60 - t * (3.2 + j * 1.6), w + 60) - 30
      let jy = 8.5 + j * 5 + sin(t * 1.1 + j * 2) * 1.2
      let beat = 0.5 + 0.5 * sin(t * 2.2 + j)
      let r: CGFloat = 2.6 + 0.5 * beat
      dot(jx, jy, r * 1.9, accent, 0.08)
      dot(jx, jy + 0.4, r, accent, 0.32, 1.05)
      dot(jx, jy + 0.2, r * 0.55, 0xffffff, 0.2, 0.8)
      for s in 0..<3 {
        let sx = jx + (CGFloat(s) - 1) * 1.1
        var pts = [P]()
        for i in 0...5 {
          let u = CGFloat(i) / 5
          pts.append(pt(sx + sin(t * 2 + u * 3 + j + CGFloat(s)) * 1.1 * u,
                        jy - 0.5 - u * (4.4 + CGFloat(s % 2))))
        }
        line(accent, 0.22, 0.55, pts)
      }
    }
    for i in 0..<(density * 4) {
      let j = CGFloat(i)
      let bx = wrapAround(j * 97.3 + 30 + sin(t * 0.6 + j) * 8, w + 20) - 10
      let by = wrapAround(j * 13.7 + t * (2.6 + CGFloat(i % 3) * 0.9), 32) - 1
      let r = 0.7 + CGFloat(i % 3) * 0.4
      ringStroke(accent, 0.4, 0.55, bx, by, r, r)
      dot(bx - r * 0.3, by + r * 0.3, r * 0.25, 0xffffff, 0.65)
    }
    for i in 0..<(density * 10) {
      let j = CGFloat(i)
      let px = wrapAround(j * 67.9 + 20 - t * (3 + CGFloat(i % 3)), w + 20) - 10
      let py = wrapAround(j * 11.3 + t * 1.4, 30)
      let tw = 0.5 + 0.5 * sin(t * 2 + j)
      dot(px, py, 1.6, accent, 0.14 * tw)
      dot(px, py, 0.55, mixHex(accent, 0xffffff, 0.5), 0.3 + 0.45 * tw)
    }
  }

  func drawJellyfish(_ t: CGFloat, power: CGFloat) {
    let main = bodyTint ?? accent
    let second = wingTint ?? mixHex(accent, 0x7C5CFF, 0.45)
    let core = flameTint ?? mixHex(accent, 0xFFF3B0, 0.5)
    let lite = mixHex(main, 0xffffff, 0.55)
    let beat = 0.5 + 0.5 * sin(t * 2.35)
    let rx = 13.4 - 2.3 * beat + 1.7 * power
    let ry = 8.2 + 1.6 * beat + 0.9 * power

    // Long trailing tentacles
    let xs: [CGFloat] = [-0.74, -0.38, 0, 0.38, 0.74]
    for (k, f) in xs.enumerated() {
      let j = CGFloat(k)
      let len = 10.5 + 3.8 * cos(j * 1.15 - 1.2) + 2.2 * power
      let x0 = f * rx * 0.92
      for s in 0...22 {
        let u = CGFloat(s) / 22
        let px =
          x0 + sin(u * 4.4 - t * 2.9 + j * 1.25) * (1.0 + 3.4 * u) * (1 - 0.3 * beat)
          + u * f * (2.2 + 4.5 * power)
        let py = -2.4 - u * len + cos(u * 3.2 - t * 2.4 + j) * 0.6
        let r = 1.35 - 0.95 * u
        let c = s % 4 == 0 ? lite : (k % 2 == 0 ? main : second)
        if s % 4 == 0 { dot(px, py, r * 3.0, main, 0.13) }
        dot(px, py, r, c, 0.9 - 0.35 * u, 0.9)
      }
    }
    // Soft oral arms
    for k in 0..<3 {
      let j = CGFloat(k)
      let x0 = (j - 1) * 3.4
      let len = 8.5 + 1.8 * power - abs(j - 1) * 1.2
      for s in 0...16 {
        let u = CGFloat(s) / 16
        let px = x0 + sin(u * 5.0 - t * 3.3 + j * 1.7) * (0.6 + 2.1 * u)
        let py = -2.0 - u * len
        dot(px, py, 1.75 * (1 - 0.55 * u), k == 1 ? lite : second, 0.5 - 0.22 * u, 1.15)
      }
    }
    // Glow halo
    dot(0, 1.0, rx * 1.5, main, 0.12 + 0.08 * power)
    dot(0, 1.2, rx * 1.14, main, 0.16 + 0.1 * beat)

    // Bell dome with scalloped skirt
    var bell = [P]()
    for s in 0...18 {
      let th = CGFloat(s) / 18 * .pi
      bell.append(pt(-rx * cos(th), 0.6 + ry * sin(th)))
    }
    let scallops = 5
    for s in 1..<(scallops * 6) {
      let f = CGFloat(s) / CGFloat(scallops * 6)
      let px = rx - 2 * rx * f
      let wave = abs(sin(f * CGFloat(scallops) * .pi))
      let py = 0.6 - 1.1 - 1.05 * wave * (1 - 0.25 * beat) - 0.3 * (1 - beat)
      bell.append(pt(px, py))
    }
    poly(main, bell, 0.92)
    var inner = [P]()
    for s in 0...18 {
      let th = CGFloat(s) / 18 * .pi
      inner.append(pt(-rx * 0.72 * cos(th), 0.2 + ry * 0.66 * sin(th)))
    }
    for s in 1..<18 {
      let f = CGFloat(s) / 18
      inner.append(pt(rx * 0.72 - 2 * rx * 0.72 * f, 0.2 + 0.5 * sin(f * .pi) * ry * 0.15))
    }
    poly(lite, inner, 0.30 + 0.12 * beat)
    for s in 0..<scallops {
      let f = (CGFloat(s) + 0.5) / CGFloat(scallops)
      let px = rx - 2 * rx * f
      let py = 0.6 - 1.15 - 0.45 * (1 - 0.25 * beat)
      dot(px, py, 2.6, main, 0.22)
      dot(px, py, 1.3, lite, 0.8)
    }
    for k in 0..<4 {
      let f = (CGFloat(k) + 0.5) / 4
      var pts = [P]()
      for s in 0...5 {
        let u = CGFloat(s) / 5
        pts.append(pt((f * 2 - 1) * rx * 0.86 * u, 0.6 + ry * 0.72 * sin(u * .pi * 0.86)))
      }
      line(mixHex(lite, 0xffffff, 0.3), 0.45, 0.6, pts)
    }

    // Glowing core
    let pulse = 0.72 + 0.28 * beat
    dot(0, 1.9, 3.4, core, 0.28 * pulse)
    dot(0, 1.7, 2.1, core, 0.85, 1.25)
    dot(-2.4, 0.2, 1.7, core, 0.7 * pulse, 1.25)
    dot(2.4, 0.2, 1.7, core, 0.7 * pulse, 1.25)
    dot(-1.9, 2.6, 0.75, 0xffffff, 0.85)
    dot(0.6, 3.6, 0.55, 0xffffff, 0.6)

    if power > 0.01 {
      let progress = 1 - power
      ringStroke(lite, 0.65 * power, 1.3, 0, 0.5, rx + 5 + 15 * progress,
                 (ry + 4 + 9 * progress) * 0.86)
      ringStroke(main, 0.4 * power, 0.8, 0, 0.5, rx + 2 + 7 * progress,
                 (ry + 2 + 4 * progress) * 0.86)
      for i in 0..<12 {
        let j = CGFloat(i)
        let a = j * 2.399 + t * 1.6
        let rr = rx + 3 + 9 * progress + 2 * sin(j * 2.1)
        dot(cos(a) * rr, 0.8 + sin(a) * rr * 0.62, 1.25 * power + 0.25,
            i % 2 == 0 ? lite : core, 0.9 * power)
      }
    }
  }
}
