import SwiftUI
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu-bar-only: no Dock icon, no Cmd+Tab entry.
        NSApp.setActivationPolicy(.accessory)
    }
}

@main
struct MinimaxUsageBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var usageStore = UsageStore()

    var body: some Scene {
        MenuBarExtra {
            MenuContent()
                .environmentObject(usageStore)
        } label: {
            HStack(spacing: 4) {
                Image(nsImage: menuBarLogo)
                Text(usageStore.menuBarTitle)
                    .foregroundStyle(usageStore.statusColor)
            }
        }
        .menuBarExtraStyle(.window)
    }
}
