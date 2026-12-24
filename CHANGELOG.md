# Changelog

Changes follow [Semantic Versioning](https://semver.org/). New entries go under Unreleased, newest first.

## Unreleased

## 0.4.0 — 2026-12-24

### Added

- Three new animals: Phoenix, Cosmic Whale and Neon Jellyfish. Tap any animal to crown it and trigger its signature flourish—a wing flare, star spout or glow pulse—or tap the sky to guide it there.
- Four new scenes: Jungle, Desert, Earth with a rotating globe, and Planets with ringed worlds.
- Expand the gallery to 48 themes across ten categories, with a category menu, search, favorites and 24 fps website previews.
- Add 30 fps (Fluid) and 60 fps (Ultra) frame-rate options. The editor preview runs at 24 fps for rates of 24 and above.

### Changed

- Animal scenes now show body, wing and flame/glow color wells in Style with creature-specific labels. The editor’s category filter is now a popup so all ten categories fit.

### Compatibility and testing

- For Apple silicon MacBook Pro models with a 1004-point Touch Bar and macOS 14 or later. The ZIP is ad hoc signed and unnotarized. GlowKeys uses private macOS interfaces that may change.
- Automated checks cover all 48 presets, the editor’s filters, animal color wells, 30/60 fps options, simulated animal taps and rendered previews. Physical Touch Bar taps for the new animals, slider adjustments, pause and lock/wake transitions still need hands-on testing for this build.

## 0.3.0 — 2026-12-22

### Added

- Choose **Keep Touch Bar awake** in the dragon menu to keep your animation visible while you read. The option is off by default and requires the keyboard backlight timeout to be set to **Never**.
- Save named layouts locally and preview, revert or delete them without changing the active strip.
- Customize dragon colors, scenery, frame rate, clock format and individual widget details in the editor.

### Changed

- Use a native AppKit editor with six previews per page. Closing it releases the editor, image previews and timer.
- Reuse the sky gradient, draw polygons directly and update clock text only when the minute changes.

### Compatibility and testing

- For Apple silicon MacBook Pro models with a 1004-point Touch Bar and macOS 14 or later. The ZIP is ad hoc signed and unnotarized. GlowKeys uses private macOS interfaces that may change.
- While you’re idle, the optional keep-awake feature briefly changes the built-in keyboard backlight timeout to 59 seconds and restores **Never**. It can increase battery use and OLED wear. Your Mac’s display sleep and lock settings stay unchanged.
- On an M1 MacBook Pro, the dragon kept moving past the usual 75-second idle cutoff. Automated checks cover the editor, saved layouts, widget controls and simulated dragon taps. Physical taps, slider adjustments, pause, switching to Apple controls and lock/wake transitions still need hands-on testing for this build.

## 0.2.0 — 2026-12-22

### Added

- Browse 24 presets in six categories with search, local favorites and a live preview.
- Switch between eight animations, adjust motion, stars and colors, and personalize the dragon badge and control buttons.
- Arrange up to three widgets using seven quick choices. The advanced editor still accepts earlier JSON layouts.
- Explore the [theme gallery](https://glowkeys-1hk.pages.dev/) in a browser before installing.

### Compatibility

- Requires an Apple silicon MacBook Pro with a 1004-point Touch Bar and macOS 14 or later. Uses private macOS interfaces. Ad hoc signed, without Apple notarization.

## 0.1.0 — 2026-12-22

### Added

- Fly a dragon through a scrolling night sky. Tap the dragon for a gold KING badge or tap the sky to breathe fire.
- Adjust brightness and audio, toggle mute and open Siri with the neon control strip.
- Open Customize from the dragon menu to change colors and speed, add animated frames, count taps or show the time.
- Pause motion or switch back to Apple controls from the menu bar.

### Compatibility

- Local checks covered rendering, configuration and simulated taps. Physical taps, Siri and hardware adjustments still need hands-on verification.

- Experimental release for Apple silicon MacBook Pro models with a physical Touch Bar and macOS 14 or later. The layout targets the 1004-point strip.
- Uses private macOS interfaces. Apple may change these in a system update. The app is ad hoc signed and has no Apple notarization.
