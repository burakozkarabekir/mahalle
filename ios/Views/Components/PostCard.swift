import SwiftUI

struct PostCard: View {
    let post: Post
    let distance: Double?
    let location: String?
    let onUpvote: () -> Void
    let onTap: () -> Void
    
    init(post: Post, distance: Double?, location: String? = nil, onUpvote: @escaping () -> Void, onTap: @escaping () -> Void) {
        self.post = post
        self.distance = distance
        self.location = location ?? post.locationDisplay
        self.onUpvote = onUpvote
        self.onTap = onTap
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 8) {
                    Text(post.category.emoji)
                        .font(.system(size: 18))
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.white.opacity(0.78)))
                    Text(post.category.displayName)
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundColor(NeoTheme.textSecondary)
                }
                
                Spacer()
                
                Text(location ?? distance.map { Distance.formatDistance($0) } ?? "")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(NeoTheme.textSecondary)
            }
            
            Text(post.title)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
            
            Text(post.body)
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(NeoTheme.textSecondary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            
            HStack {
                Button(action: onUpvote) {
                    HStack(spacing: 6) {
                        Image(systemName: "hand.thumbsup.fill")
                        Text("\(post.upvotes)")
                    }
                    .foregroundColor(NeoTheme.accent)
                }
                .buttonStyle(NeoGhostButtonStyle())
                
                Spacer()
                
                Text(TimeAgo.format(post.createdAt))
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(NeoTheme.textSecondary)
            }
        }
        .padding(18)
        .neoCard(cornerRadius: 22)
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(NeoTheme.accentSoft.opacity(0.18), lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onTapGesture {
            onTap()
        }
    }
}
