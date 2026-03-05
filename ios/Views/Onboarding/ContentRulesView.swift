import SwiftUI

struct ContentRulesView: View {
    @Binding var isAccepted: Bool
    @State private var hasScrolledToBottom = false

    var body: some View {
        VStack(spacing: 20) {
            Text("📋")
                .font(.system(size: 64))

            Text("Topluluk Kuralları")
                .font(.largeTitle)
                .fontWeight(.bold)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    RuleItem(icon: "✅", text: "Saygılı ve nazik olun")
                    RuleItem(icon: "✅", text: "Gerçek bilgiler paylaşın")
                    RuleItem(icon: "✅", text: "Kişisel bilgileri paylaşmayın")
                    RuleItem(icon: "❌", text: "Uygunsuz içerik paylaşmayın")
                    RuleItem(icon: "❌", text: "Spam veya reklam yapmayın")
                    RuleItem(icon: "❌", text: "Başkalarını rahatsız etmeyin")
                    RuleItem(icon: "🚫", text: "Nefret söylemi ve ayrımcılık yasaktır")
                    RuleItem(icon: "🔒", text: "Başkalarının kişisel bilgilerini paylaşmayın")

                    // Bottom marker to detect scroll completion
                    Color.clear
                        .frame(height: 1)
                        .onAppear {
                            hasScrolledToBottom = true
                        }
                }
                .padding()
            }
            .frame(maxHeight: 300)

            Button(action: {
                UserDefaults.standard.set(true, forKey: "hasAcceptedContentRules")
                isAccepted = true
            }) {
                Text("Kuralları Kabul Ediyorum")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(hasScrolledToBottom ? Color.blue : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(!hasScrolledToBottom)
            .padding(.horizontal)

            if !hasScrolledToBottom {
                Text("Devam etmek için kuralları sonuna kadar okuyun")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

struct RuleItem: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(icon)
                .font(.title3)
            Text(text)
                .font(.body)
            Spacer()
        }
    }
}
