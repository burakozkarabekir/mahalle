import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var showContentRules = false
    
    var body: some View {
        Group {
            if !appState.hasCompletedOnboarding {
                OnboardingView(isComplete: Binding(
                    get: { appState.hasCompletedOnboarding },
                    set: { appState.hasCompletedOnboarding = $0 }
                ))
            } else if !appState.hasAcceptedContentRules {
                ContentRulesView(isAccepted: Binding(
                    get: { appState.hasAcceptedContentRules },
                    set: { 
                        appState.hasAcceptedContentRules = $0
                        UserDefaults.standard.set($0, forKey: "hasAcceptedContentRules")
                    }
                ))
            } else {
                MainTabView()
            }
        }
        .onAppear {
            if appState.hasCompletedOnboarding && !appState.hasAcceptedContentRules {
                showContentRules = true
            }
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            NeoTheme.screenBackground
                .ignoresSafeArea()
            
            Circle()
                .fill(NeoTheme.accentSoft.opacity(0.28))
                .frame(width: 260, height: 260)
                .blur(radius: 70)
                .offset(x: -150, y: -260)
            
            Circle()
                .fill(NeoTheme.highlight.opacity(0.26))
                .frame(width: 300, height: 300)
                .blur(radius: 90)
                .offset(x: 190, y: 260)
            
            TabView(selection: $selectedTab) {
                MapView()
                    .tabItem {
                        Label("Harita", systemImage: "map")
                    }
                    .tag(0)
                
                FeedView()
                    .tabItem {
                        Label("Akış", systemImage: "list.bullet")
                    }
                    .tag(1)
                
                ProfileView()
                    .tabItem {
                        Label("Profil", systemImage: "person")
                    }
                    .tag(2)
            }
            .tint(NeoTheme.accent)
            .toolbarBackground(NeoTheme.tabBarSurface, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
        }
    }
}

enum NeoTheme {
    static let accent = Color(red: 0.04, green: 0.49, blue: 0.96)
    static let accentSoft = Color(red: 0.39, green: 0.76, blue: 0.98)
    static let highlight = Color(red: 0.99, green: 0.61, blue: 0.34)
    static let surface = Color.white.opacity(0.72)
    static let surfaceDark = Color(red: 0.13, green: 0.16, blue: 0.22)
    static let tabBarSurface = Color.white.opacity(0.82)
    static let textSecondary = Color(red: 0.27, green: 0.34, blue: 0.45)
    
    static var screenBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.96, green: 0.98, blue: 1.0),
                Color(red: 0.92, green: 0.96, blue: 1.0),
                Color(red: 0.98, green: 0.94, blue: 0.90)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct NeoCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.8),
                                NeoTheme.surface
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.95),
                                NeoTheme.accentSoft.opacity(0.28)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 12)
    }
}

struct NeoInsetModifier: ViewModifier {
    var cornerRadius: CGFloat = 16
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.64))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.white.opacity(0.75), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 6)
            )
    }
}

struct NeoPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [NeoTheme.accentSoft, NeoTheme.accent, NeoTheme.highlight],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .shadow(color: NeoTheme.accent.opacity(0.35), radius: 12, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct NeoGhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.64))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(Color.white.opacity(0.88), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 6)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension View {
    func neoCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(NeoCardModifier(cornerRadius: cornerRadius))
    }
    
    func neoInset(cornerRadius: CGFloat = 16) -> some View {
        modifier(NeoInsetModifier(cornerRadius: cornerRadius))
    }
}
