import Foundation

/// Purchasable item for the aquarium
struct ShopItem: Identifiable, Equatable {
    let id: String
    let name: String
    let category: Category
    let price: Int
    let spriteName: String

    enum Category: String, CaseIterable {
        case decoration = "Decorations"
        case tankUpgrade = "Tank Upgrades"
        case clawdSkin = "Clawd Skins"
    }

    static let catalog: [ShopItem] = [
        // Decorations
        ShopItem(id: "plant_kelp", name: "Kelp", category: .decoration, price: 50, spriteName: "deco_kelp"),
        ShopItem(id: "rock_small", name: "Small Rock", category: .decoration, price: 30, spriteName: "deco_rock_small"),
        ShopItem(id: "rock_large", name: "Large Rock", category: .decoration, price: 80, spriteName: "deco_rock_large"),
        ShopItem(id: "chest", name: "Treasure Chest", category: .decoration, price: 200, spriteName: "deco_chest"),
        ShopItem(id: "castle", name: "Mini Castle", category: .decoration, price: 500, spriteName: "deco_castle"),
        ShopItem(id: "coral_pink", name: "Pink Coral", category: .decoration, price: 120, spriteName: "deco_coral_pink"),
        ShopItem(id: "bubbler", name: "Bubbler", category: .decoration, price: 150, spriteName: "deco_bubbler"),
        ShopItem(id: "anchor", name: "Anchor", category: .decoration, price: 100, spriteName: "deco_anchor"),
    ]
}
