import SwiftUI

/// Color-codes a "percent used" value: green while there's headroom,
/// amber as it tightens, red when nearly exhausted.
func colorForUsage(percentUsed: Int) -> Color {
    switch percentUsed {
    case ..<70: return .green
    case 70..<90: return .yellow
    default: return .red
    }
}
