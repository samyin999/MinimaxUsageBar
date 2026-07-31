# MinimaxUsageBar

![build](https://github.com/samyin999/MinimaxUsageBar/actions/workflows/build.yml/badge.svg)
![license](https://img.shields.io/badge/license-MIT-lightgrey)

So I asked Claude if anyone's built a live api usage tracker for the MiniMax token plan that 
sits in your menubar, and when I alt tabbed back it returned with a fully functional tracker. 
After making a few tweaks and and polish thought I would share it for anyone also looking for this.

A macOS menu bar app showing your MiniMax Coding Plan (Token Plan) usage at a
glance — colored by how much you've used, click for a per-model breakdown.

**Token Plan / Coding Plan only.** MiniMax also offers a pay-as-you-go API
(metered per-token billing against a wallet, using a standard API Key). This
app doesn't support that — pay-as-you-go has no "% of quota remaining" to
show, since there's no fixed window to track, just a wallet balance. If
you're on pay-as-you-go, this app has nothing to poll for you.

<p align="center">
  <img src="assets/screenshot.png" width="360" alt="MinimaxUsageBar menu bar icon and popover showing per-model usage">
</p>

## Install

Download the latest `.zip` from [Releases](https://github.com/samyin999/MinimaxUsageBar/releases),
unzip, drag `MinimaxUsageBar.app` to `/Applications`, open it.

Not notarized (no paid Apple Developer account), so macOS will block the
first launch. Right-click the app → **Open** → **Open** to bypass. If it
says "damaged" instead, run `xattr -cr /Applications/MinimaxUsageBar.app`.

Click the menu bar item and enter your MiniMax **Coding Plan / Token Plan**
API key (stored in Keychain) — this is the Subscription Key from your Coding
Plan dashboard, not a standard Open Platform API key.

## Build from source

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/MinimaxUsageBar.git
cd MinimaxUsageBar
swift build -c release
.build/release/MinimaxUsageBar
```

Requires macOS 13+ and Xcode Command Line Tools. To produce a proper `.app`:

```bash
./scripts/build-app.sh 1.0.0   # -> MinimaxUsageBar-1.0.0.zip
```

Pushing a `v*` tag builds and publishes this automatically via
`.github/workflows/release.yml`.

On pay-as-you-go and want a version of this? It'd need different logic, not
just a config swap — the `coding_plan/remains` endpoint and its
window-percentage model (`UsageStore.swift` / `Models.swift`) only exist for
the Coding Plan; pay-as-you-go would need to poll wallet balance instead.

## Notes

- Colors/thresholds: `colorForUsage(percentUsed:)` in `StatusColor.swift`
- Popover layout: `MenuContent.swift`
- Refresh interval: `refreshInterval` in `UsageStore.swift` (30s default)
- MiniMax logo is their trademark, used only to identify the service; not
  covered by this repo's MIT license

## License

MIT — see [LICENSE](LICENSE).
