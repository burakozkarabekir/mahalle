import SwiftUI

struct ChannelSelector: View {
    @Binding var selectedCity: String
    @Binding var selectedNeighborhood: String?
    @State private var showCityPicker = false
    @State private var showNeighborhoodPicker = false
    
    let cities: [City] = City.turkishCities
    var neighborhoods: [String] {
        City.findNeighborhoods(forCity: selectedCity)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Kanal", systemImage: "location.fill")
                .font(.system(.caption, design: .rounded).weight(.semibold))
                .foregroundColor(NeoTheme.accent)
            
            HStack(spacing: 8) {
                Button(action: {
                    showCityPicker = true
                }) {
                    HStack(spacing: 4) {
                        Text(selectedCity)
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .foregroundColor(.primary)
                }
                .buttonStyle(NeoGhostButtonStyle())
                
                Button(action: {
                    showNeighborhoodPicker = true
                }) {
                    HStack(spacing: 4) {
                        Text(selectedNeighborhood ?? "Tüm Mahalleler")
                            .lineLimit(1)
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .foregroundColor(.primary)
                }
                .buttonStyle(NeoGhostButtonStyle())
                
                Spacer(minLength: 0)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.45))
        )
        .sheet(isPresented: $showCityPicker) {
            CityPickerView(selectedCity: $selectedCity, selectedNeighborhood: $selectedNeighborhood)
        }
        .sheet(isPresented: $showNeighborhoodPicker) {
            NeighborhoodPickerView(
                selectedNeighborhood: $selectedNeighborhood,
                neighborhoods: neighborhoods
            )
        }
    }
}

struct CityPickerView: View {
    @Binding var selectedCity: String
    @Binding var selectedNeighborhood: String?
    @Environment(\.dismiss) private var dismiss
    
    let cities = City.turkishCities
    
    var body: some View {
        NavigationView {
            List {
                ForEach(cities) { city in
                    Button(action: {
                        selectedCity = city.name
                        selectedNeighborhood = nil // Reset neighborhood when city changes
                        dismiss()
                    }) {
                        HStack {
                            Text(city.name)
                                .foregroundColor(.primary)
                            if selectedCity == city.name {
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Şehir Seç")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct NeighborhoodPickerView: View {
    @Binding var selectedNeighborhood: String?
    let neighborhoods: [String]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Button(action: {
                    selectedNeighborhood = nil
                    dismiss()
                }) {
                    HStack {
                        Text("Tüm Mahalleler")
                            .foregroundColor(.primary)
                        if selectedNeighborhood == nil {
                            Spacer()
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                ForEach(neighborhoods, id: \.self) { neighborhood in
                    Button(action: {
                        selectedNeighborhood = neighborhood
                        dismiss()
                    }) {
                        HStack {
                            Text(neighborhood)
                                .foregroundColor(.primary)
                            if selectedNeighborhood == neighborhood {
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Mahalle Seç")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
