![StatusBar27](docs/images/banner.png)

# StatusBar27

StatusBar27 brings the iOS 27 signal, Wi-Fi and battery icons to iOS 18.6 on rootless jailbreaks.

Tested on an iPhone XS Max with Dopamine.

> [!WARNING]
> This tweak is vibecoded: the code was written with AI (Claude). It has only been tested on one device, so install it at your own risk and make sure you know how to remove a tweak if SpringBoard crashes.

## Features

- **Signal:** bold, fully rounded bars
- **Wi-Fi:** thicker arcs with rounded ends and a soft dot
- **Battery:** a solid shape with no outline, showing charge level, percentage, charging bolt and Low Power Mode
- **Light and dark backgrounds:** optional contrast adjustments keep the icons readable
- **Sharp at 3x:** everything is drawn as vectors, with bars and battery edges aligned to whole pixels

![Icon states on light and dark backgrounds](docs/images/states.png)

The images on this page are renders of the tweak's icon geometry, not device screenshots. On the phone, the battery percentage uses Apple's SF Rounded font.

## Requirements

- iOS 18 on an arm64e device
- A rootless jailbreak, such as Dopamine
- ElleKit and PreferenceLoader

Other devices and iOS 18 versions may work but have not been tested.

## Install

1. Download the `.deb` from the [latest release](https://github.com/miniziki/StatusBar27/releases/latest).
2. Open it in Sileo or Zebra and install it, or use a terminal on the device:

   ```sh
   sudo dpkg -i com.statusbar27.tweak_1.1.0_iphoneos-arm64.deb
   sbreload
   ```

To remove it, uninstall it in your package manager or run `sudo dpkg -r com.statusbar27.tweak`, then respring.

## Settings

Open **Settings > StatusBar27**.

| Setting | What it does |
|---|---|
| Enabled | Turns the custom icons on or off |
| Icon Scale | Resizes the icons from 0.85x to 1.15x |
| Improve Legibility | Adds a faint contrasting edge and strengthens empty segments |
| Respring | Runs `sbreload` |

![Icon scale from 0.85x to 1.15x](docs/images/scale.png)

If the icons feel tight beside the notch, lower Icon Scale.

## Build

You need [Theos](https://theos.dev/docs/installation) and an iOS 16.5 SDK.

```sh
make package FINALPACKAGE=1
```

On Linux or WSL, also install clang 21 from your distribution and use the build script. It checks that the binaries use the arm64e format iOS 18 needs, which Theos' bundled Linux clang 11 does not produce.

```sh
bash build.sh
```

The package is written to `packages/`.

## How it works

iOS 18 has two sets of status bar classes: `STUIStatusBar*` in SystemStatusUI and `_UIStatusBar*` in UIKitCore. StatusBar27 hooks both, hides the stock layers and draws its own. When the phone is searching or has no service, the signal icon goes back to the system's own dots.

| File | Purpose |
|---|---|
| `Tweak.x` | Hooks |
| `SB27Renderer.m` | Drawing and stock layer handling |
| `SB27Geometry.h` | Icon proportions in plain C |
| `prefs/` | Settings bundle |
| `tests/preview.c` | Renders and checks the geometry without a device |

## Credits

Class layouts come from [iOS18-Runtime-Headers](https://github.com/qingralf/iOS18-Runtime-Headers). This project is not affiliated with Apple.

## License

[MIT](LICENSE)
