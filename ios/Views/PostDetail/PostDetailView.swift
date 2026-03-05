import SwiftUI

struct PostDetailView: View {
    @StateObject private var viewModel: PostDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showReportAlert = false
    @State private var showBlockAlert = false
    @State private var showReportReasonPicker = false

    init(post: Post) {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(post: post))
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            HStack(spacing: 8) {
                                Text(viewModel.post.category.emoji)
                                    .font(.title3)
                                Text(viewModel.post.category.displayName)
                                    .font(.system(.headline, design: .rounded).weight(.bold))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.white.opacity(0.68)))
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                if let distance = viewModel.distance {
                                    Text(Distance.formatDistance(distance))
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundColor(NeoTheme.textSecondary)
                                }
                                Text(viewModel.post.locationDisplay)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundColor(NeoTheme.textSecondary)
                            }
                        }

                        Text(viewModel.post.title)
                            .font(.system(.title2, design: .rounded).weight(.bold))

                        Text(viewModel.post.body)
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.primary.opacity(0.85))
                    }
                    .padding(18)
                    .neoCard(cornerRadius: 22)
                    .padding(.horizontal)

                    // Image if available
                    if viewModel.post.imageAssetId != nil {
                        PostImage(postId: viewModel.post.id)
                            .frame(maxHeight: 300)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .padding(.horizontal)
                    }

                    HStack(spacing: 20) {
                        Button(action: {
                            Task {
                                await viewModel.upvote()
                            }
                        }) {
                            Label(
                                "\(viewModel.post.upvotes)",
                                systemImage: viewModel.isUpvoting ? "hourglass" : "hand.thumbsup.fill"
                            )
                            .foregroundColor(NeoTheme.accent)
                        }
                        .buttonStyle(NeoGhostButtonStyle())
                        .disabled(viewModel.isUpvoting)

                        Spacer()

                        Text(TimeAgo.format(viewModel.post.createdAt))
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(NeoTheme.textSecondary)
                    }
                    .padding(14)
                    .neoCard(cornerRadius: 18)
                    .padding(.horizontal)

                    // Error/success message banner
                    if let message = viewModel.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(.orange)
                            Text(message)
                                .font(.system(.caption, design: .rounded).weight(.medium))
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .neoCard(cornerRadius: 12)
                        .padding(.horizontal)
                    }

                    Text("Yorumlar")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .padding(.horizontal)

                    HStack {
                        TextField("Yorum yaz...", text: $viewModel.newCommentText, axis: .vertical)
                            .font(.system(.subheadline, design: .rounded))
                            .textFieldStyle(.plain)
                            .lineLimit(3...6)
                            .padding(12)
                            .neoInset(cornerRadius: 14)

                        Button(action: {
                            Task {
                                await viewModel.addComment()
                            }
                        }) {
                            Image(systemName: "paperplane.fill")
                                .foregroundColor(.white)
                        }
                        .buttonStyle(NeoPrimaryButtonStyle())
                        .disabled(viewModel.newCommentText.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isLoading)
                    }
                    .padding(.horizontal)

                    // Comments list
                    if viewModel.isLoading && viewModel.comments.isEmpty {
                        ProgressView()
                            .padding()
                    } else if viewModel.comments.isEmpty {
                        Text("Henüz yorum yok")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        ForEach(viewModel.comments) { comment in
                            CommentRow(comment: comment)
                                .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(NeoTheme.screenBackground.ignoresSafeArea())
            .navigationTitle("Gönderi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(role: .destructive, action: {
                            showReportReasonPicker = true
                        }) {
                            Label("Şikayet Et", systemImage: "exclamationmark.triangle")
                        }

                        Button(role: .destructive, action: {
                            showBlockAlert = true
                        }) {
                            Label("Kullanıcıyı Engelle", systemImage: "person.crop.circle.badge.xmark")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .confirmationDialog("Şikayet Nedeni", isPresented: $showReportReasonPicker, titleVisibility: .visible) {
                Button("Spam veya Reklam") {
                    Task { await viewModel.report(reason: "spam") }
                }
                Button("Uygunsuz İçerik") {
                    Task { await viewModel.report(reason: "inappropriate") }
                }
                Button("Nefret Söylemi") {
                    Task { await viewModel.report(reason: "hate_speech") }
                }
                Button("Yanlış Bilgi") {
                    Task { await viewModel.report(reason: "misinformation") }
                }
                Button("Taciz / Zorbalık") {
                    Task { await viewModel.report(reason: "harassment") }
                }
                Button("İptal", role: .cancel) {}
            }
            .alert("Kullanıcıyı Engelle", isPresented: $showBlockAlert) {
                Button("İptal", role: .cancel) {}
                Button("Engelle", role: .destructive) {
                    viewModel.blockUser()
                    dismiss()
                }
            } message: {
                Text("Bu kullanıcının tüm paylaşımlarını gizlemek istediğinize emin misiniz?")
            }
            .task {
                await viewModel.loadComments()
            }
        }
    }
}

struct CommentRow: View {
    let comment: Comment

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(comment.body)
                .font(.system(.body, design: .rounded))
            Text(TimeAgo.format(comment.createdAt))
                .font(.system(.caption, design: .rounded))
                .foregroundColor(NeoTheme.textSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .neoCard(cornerRadius: 14)
    }
}
