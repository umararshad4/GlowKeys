![GlowKeys — A tiny universe on your Touch Bar](docs/banner.svg)

<div align="center">

[Explore all 48 themes](https://glowkeys-1hk.pages.dev/)　·　**[Download for Apple silicon](https://github.com/umararshad4/GlowKeys/releases/latest)**　·　[Customize](#make-it-yours)　·　[Build from source](#build-from-source)　·　[Changelog](CHANGELOG.md)

</div>

![Animated preview of the dragon flying past planets, showing its KING badge and breathing fire beside the neon controls](docs/flight.gif)

Tap the dragon to crown it **KING**. Tap a planet to send a stream of fire across the sky. Choose from three more animals—a phoenix, a cosmic whale and a neon jellyfish—and new jungle, desert, Earth and planets scenes. Your brightness and audio controls stay on the right, even when you switch apps.

> **Before you install**
> GlowKeys targets Apple silicon MacBook Pro models with a physical 1004-point Touch Bar, on macOS 14 or later. It uses private macOS interfaces that can change between releases. The ZIP is ad hoc signed and unnotarized. If Gatekeeper blocks it, build from source below.

## Take flight

1. Download the app ZIP from [Releases](https://github.com/umararshad4/GlowKeys/releases/latest), unzip it and move **GlowKeys** to Applications.
2. Open GlowKeys. Look for **🐉** in the menu bar. The dragon flies without a desktop window.
3. Use **🐉 → Show Apple controls** to get the standard strip back. Choose **Show Touch Bar** to return.

**Keep the dragon flying while you read.** If your keyboard backlight timeout is set to **Never**, choose **🐉 → Keep Touch Bar awake**. This option is off by default. It works while GlowKeys is visible, the built-in display is awake and your session is unlocked. Turn it off to let the Touch Bar dim normally.

During inactivity, GlowKeys briefly changes the built-in keyboard’s backlight timeout to 59 seconds and immediately restores **Never**. This refreshes the Touch Bar timer without sending keystrokes or preventing screen sleep. It leaves finite keyboard timeouts alone. Keeping the strip lit uses more battery and can increase OLED wear. If the app stops during the change, check the timeout in **System Settings → Keyboard**.

| Gesture | What happens |
| --- | --- |
| Tap the dragon | A gold crown follows it for two seconds at normal speed. |
| Tap a phoenix, whale or jellyfish | A gold badge appears as it flares its wings, spouts stardust or pulses its glow for two seconds. |
| Tap or drag across the sky | The dragon turns and breathes fire toward your finger. Other animals turn and glide to your finger, leaving a ripple. |
| Tap the sun or speaker | A slider opens. Tap the chevron to close it. |
| Tap the chevron from the main strip | Step brightness or volume up and down. |
| Tap the pink speaker or the orb | Toggle mute or open Siri. |
| Choose **Pause or resume** | Freeze the scene. Reduce Motion starts it paused. |

## Make it yours

![Customized strip with animated stars, XP counter, clock and aqua controls](docs/widgets.png)

### Pick a theme

Open **🐉 → Customize…** to browse 48 presets, six at a time. Filter by Fantasy, Animals, Earth, Jungle, Desert, Space, Sky, Water, Garden or Digital. Search by name or animation and use the heart to save favorites on this Mac. Pick a card to preview it, then click **Save and apply** to update the physical strip.

![The GlowKeys studio with live preview, category filters, favorites, motion and color controls](site/studio.png)

- **Scene** — Choose dragon, phoenix, whale, jellyfish, jungle, desert, earth, aurora, waves, fireflies, meteors, rain, orbit, planets or pulse. Adjust speed and density, toggle stars, or give the dragon a one-to-four-character badge. Tap a landscape scene for a ripple; tap an animal to crown it and trigger its flourish, or tap the sky to guide it. Pulse is a generated pattern and uses no audio input. Choose 10 fps for fewer redraws, 16 fps for the original rate, 24 fps for smoother motion, 30 fps for fluid motion or 60 fps for ultra-smooth motion. Hide planets or flying saucers individually.
- **Style** — Set the sky and accent colors, use multicolor buttons, switch between neon, solid and outline, and adjust corner rounding. In any animal scene, set the body, wing and flame colors independently; the labels change to match the creature (wings, fins or tentacles; fire, glow or core).
- **Widgets** — Add a clock, XP or coffee counter, starlight, moon phases, heartbeat or wave. Select a slot to edit its tint, counter label, animation frames or timing. Use Left and Right to reorder slots. Separate frames with a vertical bar, for example `✧|✦|★`. Changing presets keeps your widgets.
- **Advanced** — Open the JSON editor for custom frame sequences and colors. Choose **Load example** to try the configuration below. Invalid settings leave the last saved layout intact.

### Save a look

**Save layout…** stores the preview under a new name on your Mac. **My layouts** loads a copy to preview or lets you delete a saved layout. **Revert** reloads the settings currently applied to the strip. **Defaults** previews the original dragon. **Save and apply** applies your changes and resets counters. Close Customize to release the editor and discard unsaved edits.

### Custom frames

```json
{
  "accent": "#5EFCE8",
  "sky": "#411963",
  "speed": 1.2,
  "widgets": [
    { "kind": "frames", "frames": ["✦ · ·", "· ✦ ·", "· · ✦", "· ✦ ·"], "interval": 0.35, "color": "#FFD16B" },
    { "kind": "counter", "label": "XP", "color": "#FF87C8" },
    { "kind": "clock" }
  ]
}
```

| Option | Try this |
| --- | --- |
| `frames` | Write 1–60 frames of up to eight characters each. Tap the widget to freeze or resume. One frame makes a static label. |
| `interval` | Choose 0.1–60 seconds per frame at normal speed. |
| `counter` | Tap to add a point. The label takes up to four characters. Counts reset when you apply a layout or quit. |
| `clock` | Show local time. The default is 24-hour format. |
| `accent`, `sky`, `color` | Set the control tint, horizon and individual widget colors with six-digit hex values. |
| `scene`, `style` | Use the lowercase names under Scene and Style above. |
| `badge`, `stars` | Set the dragon label and toggle stars with true or false. |
| `density`, `radius` | Choose an integer density from 1–5 and a corner radius from 0–14. |
| `fps` | Animation refresh rate of 10, 16, 24, 30 or 60. |
| `body`, `wing`, `flame` | Use six-digit hex colors to tint the animal, its wings/fins/tentacles and its fire/glow/core. |
| `aliens`, `planets`, `clock12` | Toggle the dragon scenery and 12-hour clock display with true or false. |
| `speed` | Set the animation rate from 0.25 to 3. The default is 1. |

Use up to three widgets in the order you want them to appear. **Defaults → Save and apply** restores the original scene. Settings live in `~/Library/Application Support/GlowKeys/settings.json`. The [example](Example.json) uses only data. Widgets cannot run shell commands.

## Build from source

Use a Mac with Xcode Command Line Tools installed. Quit any running copy of GlowKeys first.

```sh
git clone https://github.com/umararshad4/GlowKeys.git
cd GlowKeys
./scripts/test.sh
open build/GlowKeys.app
```

The app uses Swift, AppKit and a small [Objective-C bridge](Sources/Global.m). It requires no third-party packages. Tests exercise configuration, layout and interaction logic without changing your volume or brightness. Hardware behavior still needs a Touch Bar.

<details>
<summary><strong>Troubleshooting and removal</strong></summary>

- If the dragon disappears, choose **Show Touch Bar**. A warning icon means the private Touch Bar hooks were unavailable.
- If a slider cannot read a level, GlowKeys returns to Apple controls. Brightness targets the main display.
- Choose **Quit GlowKeys** before removing the app. Delete the settings file above if you want to remove your saved layout too.

</details>

[Release process](docs/RELEASING.md) · [Report a bug](https://github.com/umararshad4/GlowKeys/issues/new) · [Source](Sources)
