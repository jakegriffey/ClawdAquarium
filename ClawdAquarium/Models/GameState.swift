import Foundation
import Combine

/// Persistent game state — coins, streak, owned items
final class GameState: ObservableObject {
    @Published var coins: Int {
        didSet { save() }
    }
    @Published var streak: Int {
        didSet { save() }
    }
    @Published var totalApproved: Int {
        didSet { save() }
    }
    @Published var totalDenied: Int {
        didSet { save() }
    }
    @Published var ownedDecorations: Set<String> {
        didSet { save() }
    }

    private let store: UserDefaults
    private static let coinsKey = "clawd_coins"
    private static let streakKey = "clawd_streak"
    private static let approvedKey = "clawd_total_approved"
    private static let deniedKey = "clawd_total_denied"
    private static let decorationsKey = "clawd_decorations"

    init(store: UserDefaults = .standard) {
        self.store = store
        self.coins = store.integer(forKey: Self.coinsKey)
        self.streak = store.integer(forKey: Self.streakKey)
        self.totalApproved = store.integer(forKey: Self.approvedKey)
        self.totalDenied = store.integer(forKey: Self.deniedKey)
        self.ownedDecorations = Set(store.stringArray(forKey: Self.decorationsKey) ?? [])
    }

    func earnCoins(_ amount: Int) {
        coins += amount
    }

    func spendCoins(_ amount: Int) -> Bool {
        guard coins >= amount else { return false }
        coins -= amount
        return true
    }

    func incrementStreak() {
        streak += 1
    }

    func resetStreak() {
        streak = 0
    }

    func recordApproval() {
        totalApproved += 1
    }

    func recordDenial() {
        totalDenied += 1
    }

    private func save() {
        store.set(coins, forKey: Self.coinsKey)
        store.set(streak, forKey: Self.streakKey)
        store.set(totalApproved, forKey: Self.approvedKey)
        store.set(totalDenied, forKey: Self.deniedKey)
        store.set(Array(ownedDecorations), forKey: Self.decorationsKey)
    }
}
