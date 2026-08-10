# PointerHop

PointerHop is a lightweight macOS menu bar utility for jumping the pointer between displays.

Hold one configurable trigger key, press the number shown on the destination display, and PointerHop will:

1. restore the last pointer position on that display;
2. move the pointer there instantly; and
3. activate the frontmost visible window on that display without clicking.

## Status

PointerHop is an early macOS MVP. It currently targets:

- macOS 15 or newer;
- Apple Silicon;
- native Swift and AppKit;
- Simplified Chinese as the default interface language;
- no network access, accounts, analytics, or runtime dependencies.

## Features

- Menu bar only; no Dock icon.
- Configurable single-key hold trigger, defaulting to Right Option.
- Left and right modifier keys are treated as distinct physical buttons.
- Lightweight non-interactive labels on every connected display.
- Stable display identity across reconnects when macOS exposes a display UUID.
- Normalized pointer history that survives resolution, scaling, rotation, and arrangement changes.
- Display hot-plug handling.
- Mirrored displays treated as a single logical destination.
- Accessibility-based activation of the destination display's frontmost visible window.
- Optional launch at login.

## Build

Requirements:

- macOS 15+
- Apple Silicon Mac
- Xcode 16 or newer with the macOS SDK

Run the test suite and debug build:

```sh
swift test
swift build
```

Create a local application bundle:

```sh
./Scripts/build-app.sh
```

The resulting app is written to `dist/PointerHop.app`. The script uses ad-hoc signing by default. Set `CODESIGN_IDENTITY` to use a Developer ID identity:

```sh
CODESIGN_IDENTITY="Developer ID Application: Example" ./Scripts/build-app.sh
```

## First launch

PointerHop needs macOS Accessibility permission to listen for the configured trigger key, move the pointer, and activate another application's window.

1. Launch `dist/PointerHop.app`.
2. Approve the Accessibility prompt.
3. If required, enable PointerHop in **System Settings → Privacy & Security → Accessibility**.
4. Hold the default trigger, **Right Option**, for about 150 ms, then press the number shown on the destination display.

## Architecture

The repository separates portable, testable behavior from macOS APIs:

- `PointerHopCore`: trigger-key matching, display labels, and coordinate normalization.
- `PointerHopMac`: AppKit lifecycle, event taps, overlays, accessibility, and pointer movement.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for details.

## Privacy

PointerHop works entirely on-device. It does not include networking, telemetry, crash reporting, or analytics.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Security issues should follow [SECURITY.md](SECURITY.md).

## License

MIT. See [LICENSE](LICENSE).
