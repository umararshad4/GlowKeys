![GlowKeys — A tiny universe on your Touch Bar](docs/banner.svg)

<div align="center">

**[Download for Apple silicon](https://github.com/umararshad4/GlowKeys/releases/latest)**　·　[Customize](#make-it-yours)　·　[Build from source](#build-from-source)　·　[Changelog](CHANGELOG.md)

</div>

![Animated preview of the dragon flying past planets, showing its KING badge and breathing fire beside the neon controls](docs/flight.gif)

Tap the dragon to crown it **KING**. Tap a planet to send a stream of fire across the sky. Your brightness and audio controls stay on the right, even when you switch apps.

> **Before you install**
> GlowKeys targets Apple silicon MacBook Pro models with a physical 1004-point Touch Bar, on macOS 14 or later. It uses private macOS interfaces that can change between releases. The ZIP is ad hoc signed and unnotarized. If Gatekeeper blocks it, build from source below.

## Take flight

1. Download the app ZIP from [Releases](https://github.com/umararshad4/GlowKeys/releases/latest), unzip it and move **GlowKeys** to Applications.
2. Open GlowKeys. Look for **🐉** in the menu bar. The dragon flies without a desktop window.
3. Use **🐉 → Show Apple controls** to get the standard strip back. Choose **Show dragon** to return.

| Gesture | What happens |
| --- | --- |
| Tap the dragon | A gold crown follows it for two seconds at normal speed. |
| Tap or drag across the sky | The dragon turns and breathes fire toward your finger. |
| Tap the sun or speaker | A slider opens. Tap the chevron to close it. |
| Tap the chevron from the main strip | Step brightness or volume up and down. |
| Tap the pink speaker or the orb | Toggle mute or open Siri. |
| Choose **Pause or resume** | Freeze the scene. Reduce Motion starts it paused. |

## Make it yours

![Customized strip with animated stars, XP counter, clock and aqua controls](docs/widgets.png)

Open **🐉 → Customize… → Load example**. Edit the JSON and choose **Save and apply**. The strip changes immediately. Invalid settings leave your last saved layout intact.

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
| `clock` | Show local time in 24-hour format. |
| `accent`, `sky`, `color` | Set the control tint, horizon and individual widget colors with six-digit hex values. |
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

- If the dragon disappears, choose **Show dragon**. A warning icon means the private Touch Bar hooks were unavailable.
- If a slider cannot read a level, GlowKeys returns to Apple controls. Brightness targets the main display.
- Choose **Quit dragon** before removing the app. Delete the settings file above if you want to remove your saved layout too.

</details>

[Release process](docs/RELEASING.md) · [Report a bug](https://github.com/umararshad4/GlowKeys/issues/new) · [Source](Sources)
