import SwiftUI

struct CategoryFilter: View {
    @Binding var selectedCategory: PostCategory?
    let categories: [PostCategory]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryButton(
                    title: "Tümü",
                    emoji: "📋",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                ForEach(categories, id: \.self) { category in
                    CategoryButton(
                        title: category.displayName,
                        emoji: category.emoji,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
        }
        .scrollClipDisabled()
    }
}

struct CategoryButton: View {
    let title: String
    let emoji: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(emoji)
                Text(title)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundColor(isSelected ? .white : .primary)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        isSelected
                            ? AnyShapeStyle(
                                LinearGradient(
                                    colors: [NeoTheme.accentSoft, NeoTheme.accent, NeoTheme.highlight],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            : AnyShapeStyle(Color.white.opacity(0.62))
                    )
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(isSelected ? Color.clear : Color.white.opacity(0.92), lineWidth: 1)
            )
            .shadow(color: isSelected ? NeoTheme.accent.opacity(0.3) : Color.black.opacity(0.05), radius: 10, x: 0, y: 6)
        }
    }
}
