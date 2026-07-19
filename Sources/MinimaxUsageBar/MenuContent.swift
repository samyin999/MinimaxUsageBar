import SwiftUI
import AppKit

struct MenuContent: View {
    @EnvironmentObject var store: UsageStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()

            if store.apiKey == nil {
                emptyState
            } else {
                mainContent(for: store)
            }

            Divider()
            footer
        }
        .frame(width: 300)
        .padding(.vertical, 8)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(nsImage: menuBarLogo)
                .resizable()
                .frame(width: 22, height: 22)
            Text("MiniMax Usage")
                .font(.headline)
            Spacer()
            if store.apiKey != nil {
                Button {
                    store.refresh()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.plain)
                .help("Refresh now")
            }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("No API key set")
                .foregroundStyle(.secondary)
            Button("Set API Key…") { store.promptForAPIKey() }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private func mainContent(for store: UsageStore) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if let error = store.lastError {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
                    .font(.caption)
            }
            if store.models.isEmpty && store.lastError == nil {
                Text("Loading…").foregroundStyle(.secondary)
            } else {
                ForEach(store.models) { model in
                    modelCard(model)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private func modelCard(_ model: ModelRemain) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(model.modelName.capitalized)
                .font(.subheadline).bold()

            usageRow(label: "5h window", percentUsed: 100 - model.currentIntervalRemainingPercent, reset: model.intervalResetDescription)
            usageRow(label: "Weekly", percentUsed: 100 - model.currentWeeklyRemainingPercent, reset: model.weeklyResetDescription)
        }
    }

    private func usageRow(label: String, percentUsed: Int, reset: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(percentUsed)% used · resets \(reset)")
                    .font(.caption)
                    .foregroundStyle(colorForUsage(percentUsed: percentUsed))
            }
            ProgressView(value: Double(percentUsed), total: 100)
                .tint(colorForUsage(percentUsed: percentUsed))
        }
    }

    private var footer: some View {
        HStack {
            Button("Update API Key…") { store.promptForAPIKey() }
                .buttonStyle(.plain)
                .font(.caption)
            Spacer()
            Button("Quit") { NSApplication.shared.terminate(nil) }
                .buttonStyle(.plain)
                .font(.caption)
        }
        .padding(.horizontal, 12)
        .padding(.top, 4)
    }
}
