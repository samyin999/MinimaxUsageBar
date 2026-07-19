import AppKit

/// The MiniMax logo, used both as the status bar icon and in the popover header.
///
/// Deliberately avoids `Bundle.module`: its generated accessor only looks in
/// `Bundle.main.bundleURL` (the .app root) or a build-machine-only absolute
/// path, and a resource bundle sitting loose in the .app root breaks
/// codesigning ("unsealed contents present in the bundle root"). Instead the
/// packaged .app ships the PNG directly under Contents/Resources (see
/// scripts/build-app.sh), which `Bundle.main` resolves correctly and which
/// codesign has no issue with.
let menuBarLogo: NSImage = {
    guard let image = loadMenuBarIconImage() else {
        // Fallback so the app still runs if the resource is somehow missing.
        return NSImage(systemSymbolName: "bolt.circle", accessibilityDescription: "MiniMax") ?? NSImage()
    }
    image.size = NSSize(width: 18, height: 18)
    image.isTemplate = false // keep the brand colors, don't tint to monochrome
    return image
}()

private func loadMenuBarIconImage() -> NSImage? {
    // Packaged .app: PNG lives directly in Contents/Resources.
    if let url = Bundle.main.url(forResource: "MenuBarIcon", withExtension: "png") {
        return NSImage(contentsOf: url)
    }
    // `swift run` / raw executable: SwiftPM copies resources into a bundle
    // sitting next to the built binary, not into a real Bundle.main.
    let devURL = Bundle.main.bundleURL
        .appendingPathComponent("MinimaxUsageBar_MinimaxUsageBar.bundle")
        .appendingPathComponent("MenuBarIcon.png")
    return NSImage(contentsOf: devURL)
}
