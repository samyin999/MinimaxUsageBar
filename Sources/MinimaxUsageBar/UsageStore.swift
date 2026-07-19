import Foundation
import SwiftUI
import AppKit

private let apiKeyStorageKey = "minimax_api_key"

@MainActor
final class UsageStore: ObservableObject {
    @Published var models: [ModelRemain] = []
    @Published var lastError: String?
    @Published var apiKey: String? = KeychainHelper.shared.load(key: apiKeyStorageKey)

    private var timer: Timer?
    private let endpoint = URL(string: "https://api.minimax.io/v1/api/openplatform/coding_plan/remains")!
    let refreshInterval: TimeInterval = 30

    init() {
        if apiKey != nil {
            refresh()
        }
        timer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { _ in
            Task { @MainActor [weak self] in self?.refresh() }
        }
    }

    /// Percent of 5h-window quota *used* (inverted from the API's
    /// remaining-percent), taking whichever model is tightest.
    var usagePercent: Int? {
        guard !models.isEmpty else { return nil }
        guard let minRemaining = models.map(\.currentIntervalRemainingPercent).min() else { return nil }
        return 100 - minRemaining
    }

    /// Text shown directly in the menu bar, next to the logo icon.
    var menuBarTitle: String {
        guard apiKey != nil else { return "–" }
        guard let pct = usagePercent else {
            return lastError != nil ? "!" : "…"
        }
        return "\(pct)%"
    }

    /// Color for the menu bar text and popover accents.
    var statusColor: Color {
        guard let pct = usagePercent else { return .secondary }
        return colorForUsage(percentUsed: pct)
    }

    func refresh() {
        guard let key = apiKey else { return }
        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        Task {
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                    let code = (response as? HTTPURLResponse)?.statusCode ?? -1
                    self.lastError = "HTTP \(code)"
                    return
                }
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let decoded = try decoder.decode(CodingPlanResponse.self, from: data)
                self.models = decoded.modelRemains
                self.lastError = nil
            } catch {
                self.lastError = error.localizedDescription
            }
        }
    }

    func promptForAPIKey() {
        let alert = NSAlert()
        alert.messageText = "MiniMax API Key"
        alert.informativeText = "Enter your MiniMax Coding Plan API key. It's stored in the macOS Keychain, not in plaintext."
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")

        let input = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        input.stringValue = apiKey ?? ""
        alert.accessoryView = input

        NSApp.activate(ignoringOtherApps: true)
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            let value = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !value.isEmpty {
                KeychainHelper.shared.save(key: apiKeyStorageKey, value: value)
                apiKey = value
                refresh()
            }
        }
    }
}
