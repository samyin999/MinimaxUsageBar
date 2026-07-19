import Foundation

struct CodingPlanResponse: Codable {
    let modelRemains: [ModelRemain]
    let baseResp: BaseResp?
}

struct BaseResp: Codable {
    let statusCode: Int?
    let statusMsg: String?
}

/// Matches the verified response of
/// https://api.minimax.io/v1/api/openplatform/coding_plan/remains
struct ModelRemain: Codable, Identifiable {
    var id: String { modelName + String(startTime) }

    // 5-hour rolling window
    let startTime: Int64
    let endTime: Int64
    let remainsTime: Int64
    let currentIntervalTotalCount: Int
    let currentIntervalUsageCount: Int
    let currentIntervalStatus: Int
    let currentIntervalRemainingPercent: Int

    // Weekly window
    let weeklyStartTime: Int64
    let weeklyEndTime: Int64
    let weeklyRemainsTime: Int64
    let currentWeeklyTotalCount: Int
    let currentWeeklyUsageCount: Int
    let currentWeeklyStatus: Int
    let currentWeeklyRemainingPercent: Int

    let modelName: String

    var intervalResetDescription: String { Self.describe(endTime) }
    var weeklyResetDescription: String { Self.describe(weeklyEndTime) }

    /// Human readable "in Xh Ym" until a given epoch-millis timestamp.
    private static func describe(_ epochMillis: Int64) -> String {
        let resetDate = Date(timeIntervalSince1970: Double(epochMillis) / 1000)
        let interval = resetDate.timeIntervalSinceNow
        if interval <= 0 { return "now" }
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 { return "in \(hours)h \(minutes)m" }
        return "in \(minutes)m"
    }
}
