import SwiftUI
import CoreLocation
import CoreData

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showSettings = false
    @State private var debugMessage: String?
    @Environment(\.managedObjectContext) private var viewContext
    
    
    var body: some View {
        NavigationView {
            ZStack {
                NeoTheme.screenBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Profil")
                                .font(.system(.title, design: .rounded).weight(.bold))
                            HStack(alignment: .center, spacing: 14) {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [NeoTheme.accentSoft, NeoTheme.accent, NeoTheme.highlight],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 68, height: 68)
                                    .overlay {
                                        Text(viewModel.user.nickname.prefix(1).uppercased())
                                            .font(.system(.title2, design: .rounded).weight(.bold))
                                            .foregroundColor(.white)
                                    }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    if viewModel.isEditing {
                                        TextField("Takma ad", text: $viewModel.nickname)
                                            .font(.system(.headline, design: .rounded))
                                            .textFieldStyle(.plain)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 8)
                                            .neoInset(cornerRadius: 12)
                                    } else {
                                        Text(viewModel.user.nickname)
                                            .font(.system(.headline, design: .rounded).weight(.bold))
                                    }
                                    Text("Kullanıcı ID: \(viewModel.user.id.prefix(8))...")
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundColor(NeoTheme.textSecondary)
                                }
                                
                                Spacer()
                                
                                if viewModel.isEditing {
                                    Button("Kaydet") {
                                        viewModel.updateNickname()
                                    }
                                    .buttonStyle(NeoPrimaryButtonStyle())
                                } else {
                                    Button("Düzenle") {
                                        viewModel.isEditing = true
                                    }
                                    .buttonStyle(NeoGhostButtonStyle())
                                }
                            }
                        }
                        .padding(16)
                        .neoCard(cornerRadius: 24)
                        
                        VStack(spacing: 12) {
                            Button(action: {
                                showSettings = true
                            }) {
                                Label("Ayarlar", systemImage: "gearshape.fill")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(NeoGhostButtonStyle())
                        }
                        .padding(16)
                        .neoCard(cornerRadius: 20)
                        
                        #if DEBUG
                        VStack(spacing: 12) {
                            Button(action: {
                                let seedCenter = LocationService.shared.currentLocation
                                    ?? CLLocation(latitude: 41.0151, longitude: 28.9795)
                                let inserted = SeedData.seedSamplePosts(
                                    context: viewContext,
                                    center: seedCenter,
                                    city: "İstanbul",
                                    neighborhood: "Kadıköy"
                                )
                                debugMessage = inserted == 10
                                    ? "10 örnek paylaşım eklendi"
                                    : "Örnek paylaşım eklenemedi"
                            }) {
                                Label("10 Örnek Paylaşım Ekle", systemImage: "plus.circle.fill")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(NeoPrimaryButtonStyle())
                            
                            if let debugMessage = debugMessage {
                                Text(debugMessage)
                                    .font(.system(.caption, design: .rounded).weight(.semibold))
                                    .foregroundColor(NeoTheme.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(16)
                        .neoCard(cornerRadius: 20)
                        #endif
                        
                        HStack {
                            Text("Versiyon")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(NeoTheme.textSecondary)
                        }
                        .font(.system(.subheadline, design: .rounded))
                        .padding(16)
                        .neoCard(cornerRadius: 18)
                    }
                    .padding()
                }
            }
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .onAppear {
                viewModel.refresh()
            }
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some View {
        NavigationView {
            List {
                Section("Uygulama") {
                    Button(action: {
                        hasCompletedOnboarding = false
                        dismiss()
                    }) {
                        Text("Onboarding'i Tekrar Göster")
                    }
                }
            }
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
}
