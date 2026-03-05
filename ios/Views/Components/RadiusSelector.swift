import SwiftUI

struct RadiusSelector: View {
    @Binding var radiusMeters: Int
    let onRadiusChanged: (Int) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Yarıçap: \(radiusMeters / 1000) km")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Slider(
                value: Binding(
                    get: { Double(radiusMeters) },
                    set: { newValue in
                        radiusMeters = Int(newValue)
                        onRadiusChanged(radiusMeters)
                    }
                ),
                in: 1000...5000,
                step: 1000
            )
            
            HStack {
                Text("1 km")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("5 km")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

