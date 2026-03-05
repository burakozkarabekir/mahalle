import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 16) {
            Text(icon)
                .font(.system(size: 64))
                .padding(12)
                .background(Circle().fill(Color.white.opacity(0.65)))
            Text(title)
                .font(.system(.headline, design: .rounded).weight(.bold))
            Text(message)
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(NeoTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(24)
        .neoCard(cornerRadius: 22)
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(NeoTheme.accentSoft.opacity(0.2), lineWidth: 1)
        )
        .padding()
    }
}
