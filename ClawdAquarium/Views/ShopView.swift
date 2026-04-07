import SwiftUI

/// Shop overlay for purchasing decorations
struct ShopView: View {
    @ObservedObject var gameState: GameState
    let onDismiss: () -> Void
    @State private var selectedCategory: ShopItem.Category = .decoration

    var body: some View {
        ZStack {
            // Dimmed backdrop
            Color.black.opacity(0.5)
                .onTapGesture { onDismiss() }

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Aquarium Shop")
                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Spacer()
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.yellow)
                            .frame(width: 12, height: 12)
                        Text("\(gameState.coins)")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(.yellow)
                    }
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
                .padding(12)

                // Category tabs
                HStack(spacing: 0) {
                    ForEach(ShopItem.Category.allCases, id: \.rawValue) { category in
                        Button(action: { selectedCategory = category }) {
                            Text(category.rawValue)
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundColor(selectedCategory == category ? .white : .white.opacity(0.5))
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                                .background(
                                    selectedCategory == category
                                        ? Color.white.opacity(0.15)
                                        : Color.clear
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(Color.white.opacity(0.05))

                // Items grid
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                    ], spacing: 10) {
                        ForEach(itemsForCategory) { item in
                            ShopItemCard(
                                item: item,
                                owned: gameState.ownedDecorations.contains(item.id),
                                canAfford: gameState.coins >= item.price,
                                onPurchase: { purchase(item) }
                            )
                        }
                    }
                    .padding(12)
                }
            }
            .frame(width: 340, height: 280)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(nsColor: NSColor(red: 0.1, green: 0.12, blue: 0.18, alpha: 0.95)))
                    .shadow(radius: 15)
            )
        }
    }

    private var itemsForCategory: [ShopItem] {
        ShopItem.catalog.filter { $0.category == selectedCategory }
    }

    private func purchase(_ item: ShopItem) {
        guard !gameState.ownedDecorations.contains(item.id) else { return }
        if gameState.spendCoins(item.price) {
            gameState.ownedDecorations.insert(item.id)
        }
    }
}

struct ShopItemCard: View {
    let item: ShopItem
    let owned: Bool
    let canAfford: Bool
    let onPurchase: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            // Placeholder icon
            RoundedRectangle(cornerRadius: 6)
                .fill(owned ? Color.green.opacity(0.2) : Color.white.opacity(0.08))
                .frame(height: 50)
                .overlay(
                    Image(systemName: owned ? "checkmark" : itemIcon)
                        .font(.system(size: 20))
                        .foregroundColor(owned ? .green : .white.opacity(0.5))
                )

            Text(item.name)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(.white)

            if owned {
                Text("Owned")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.green.opacity(0.7))
            } else {
                Button(action: onPurchase) {
                    HStack(spacing: 2) {
                        Circle()
                            .fill(Color.yellow)
                            .frame(width: 8, height: 8)
                        Text("\(item.price)")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    }
                    .foregroundColor(canAfford ? .yellow : .gray)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(canAfford ? Color.yellow.opacity(0.15) : Color.gray.opacity(0.1))
                    )
                }
                .buttonStyle(.plain)
                .disabled(!canAfford)
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.05))
        )
    }

    private var itemIcon: String {
        switch item.id {
        case "plant_kelp": return "leaf"
        case "rock_small", "rock_large": return "mountain.2"
        case "chest": return "shippingbox"
        case "castle": return "building.columns"
        case "coral_pink": return "wand.and.stars"
        case "bubbler": return "bubbles.and.sparkles"
        case "anchor": return "anchor"
        default: return "cube"
        }
    }
}
