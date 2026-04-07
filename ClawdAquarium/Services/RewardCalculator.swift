import Foundation

/// Calculates coin rewards based on response speed
struct RewardCalculator {
    /// Base reward for any response
    static let baseReward: Int = 100

    /// Minimum reward even for very slow responses
    static let minimumReward: Int = 10

    /// Coins lost per second of delay
    static let decayPerSecond: Double = 3.0

    /// Seconds threshold for a "fast" response (maintains streak)
    static let fastThreshold: TimeInterval = 5.0

    /// Seconds threshold where streak resets
    static let streakResetThreshold: TimeInterval = 30.0

    /// Streak multiplier increment per fast response
    static let streakIncrement: Double = 0.1

    /// Maximum streak multiplier
    static let maxMultiplier: Double = 3.0

    /// Calculate reward for a permission response
    static func calculate(elapsedSeconds: TimeInterval, currentStreak: Int) -> RewardResult {
        // Base reward decays with time
        let decayed = Double(baseReward) - (elapsedSeconds * decayPerSecond)
        let baseCoins = max(Double(minimumReward), decayed)

        // Streak multiplier
        let multiplier = min(maxMultiplier, 1.0 + Double(currentStreak) * streakIncrement)
        let totalCoins = Int(baseCoins * multiplier)

        // Streak update
        let isFast = elapsedSeconds <= fastThreshold
        let streakBroken = elapsedSeconds > streakResetThreshold

        return RewardResult(
            coins: totalCoins,
            multiplier: multiplier,
            isFastResponse: isFast,
            streakBroken: streakBroken
        )
    }
}

struct RewardResult {
    let coins: Int
    let multiplier: Double
    let isFastResponse: Bool
    let streakBroken: Bool
}
