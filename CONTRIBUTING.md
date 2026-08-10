# Contributing

Thank you for helping improve PointerHop.

## Development

1. Use an Apple Silicon Mac running macOS 15 or newer.
2. Create a focused branch from `main`.
3. Run `swift test` before opening a pull request.
4. Keep platform-independent behavior in `PointerHopCore` when practical.
5. Avoid new runtime dependencies unless they materially improve reliability or accessibility.

## Pull requests

Pull requests should explain:

- the user-visible behavior;
- why the change is needed;
- display arrangements and macOS features tested;
- whether Accessibility permission behavior changes.

For UI changes, include screenshots or a short recording when possible.

## Coding principles

- Prefer event-driven work over polling.
- Never write to UserDefaults for every pointer event.
- Do not retain window titles, keystrokes, or application activity.
- Treat event-tap failure as recoverable.
- Add unit tests for portable logic and focused manual test notes for macOS integration behavior.
