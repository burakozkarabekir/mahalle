import SwiftUI
import CoreLocation

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedPost: Post?
    @State private var showCreatePost = false
    
    var body: some View {
        NavigationView {
            ZStack {
                NeoTheme.screenBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Mahalle Akışı")
                                        .font(.system(.title, design: .rounded).weight(.bold))
                                    Text("Yakınındaki konuşmaları anlık takip et")
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundColor(NeoTheme.textSecondary)
                                }
                                Spacer()
                                Text("CANLI")
                                    .font(.system(.caption2, design: .rounded).weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .foregroundColor(NeoTheme.accent)
                                    .background(Capsule().fill(Color.white.opacity(0.75)))
                            }
                            
                            ChannelSelector(
                                selectedCity: $viewModel.selectedCity,
                                selectedNeighborhood: $viewModel.selectedNeighborhood
                            )
                            .onChange(of: viewModel.selectedCity) { _, _ in
                                Task {
                                    await viewModel.loadPostsByChannel()
                                }
                            }
                            .onChange(of: viewModel.selectedNeighborhood) { _, _ in
                                Task {
                                    await viewModel.loadPostsByChannel()
                                }
                            }
                        }
                        .padding(18)
                        .neoCard(cornerRadius: 24)
                        .padding(.horizontal)
                        .padding(.top, 10)
                        
                        CategoryFilter(
                            selectedCategory: Binding(
                                get: { viewModel.selectedCategory },
                                set: { viewModel.selectCategory($0) }
                            ),
                            categories: PostCategory.allCases
                        )
                        
                        if viewModel.posts.isEmpty && !viewModel.isLoading {
                            EmptyStateView(
                                icon: "📭",
                                title: "Henüz paylaşım yok",
                                message: "Bu kanalda henüz paylaşım bulunmuyor"
                            )
                        } else if viewModel.isLoading {
                            ForEach(0..<3) { _ in
                                SkeletonView()
                                    .padding(.horizontal)
                            }
                        } else {
                            ForEach(viewModel.posts) { post in
                                PostCard(
                                    post: post,
                                    distance: nil,
                                    location: post.locationDisplay,
                                    onUpvote: {
                                        Task {
                                            await viewModel.upvote(postId: post.id)
                                        }
                                    },
                                    onTap: {
                                        selectedPost = post
                                    }
                                )
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                
                if let error = viewModel.errorMessage {
                    VStack {
                        Spacer()
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red.opacity(0.9))
                            Text(error)
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .neoCard(cornerRadius: 14)
                        .padding()
                    }
                }
                
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showCreatePost = true
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "square.and.pencil")
                                Text("Yeni Paylaşım")
                            }
                        }
                        .buttonStyle(NeoPrimaryButtonStyle())
                        .padding()
                    }
                }
            }
            .navigationTitle("Akış")
            .navigationBarTitleDisplayMode(.inline)
            .refreshable {
                await viewModel.refresh()
            }
        }
        .sheet(isPresented: $showCreatePost) {
            CreatePostView()
        }
        .sheet(item: $selectedPost) { post in
            PostDetailView(post: post)
        }
    }
}
