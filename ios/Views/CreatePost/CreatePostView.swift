import SwiftUI
import PhotosUI

struct CreatePostView: View {
    @StateObject private var viewModel = CreatePostViewModel()
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingImagePicker = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case title, body
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Channel Selection Card
                        ChannelSelectionCard(
                            selectedCity: $viewModel.selectedCity,
                            selectedNeighborhood: $viewModel.selectedNeighborhood,
                            availableCities: viewModel.availableCities,
                            availableNeighborhoods: viewModel.availableNeighborhoods,
                            onCityChanged: { viewModel.updateNeighborhoods() }
                        )
                        
                        // Category Selection
                        CategorySelectionCard(
                            selectedCategory: $viewModel.selectedCategory
                        )
                        
                        // Title Input Card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "text.bubble.fill")
                                    .foregroundColor(.blue)
                                Text("Başlık")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                            }
                            
                            TextField("Örn: Komşu gürültü yapıyor", text: $viewModel.title)
                                .textFieldStyle(.plain)
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(12)
                                .focused($focusedField, equals: .title)
                                .submitLabel(.next)
                                .onSubmit {
                                    focusedField = .body
                                }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                        
                        // Body Input Card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "doc.text.fill")
                                    .foregroundColor(.green)
                                Text("Detaylar")
                                    .font(.headline)
                                
                                Spacer()
                                
                                Text("\(viewModel.body.count)/500")
                                    .font(.caption)
                                    .foregroundColor(viewModel.body.count > 500 ? .red : .secondary)
                            }
                            
                            ZStack(alignment: .topLeading) {
                                if viewModel.body.isEmpty {
                                    Text("Paylaşımınızın detaylarını yazın...")
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                }
                                
                                TextEditor(text: $viewModel.body)
                                    .frame(minHeight: 120)
                                    .padding(8)
                                    .background(Color(.secondarySystemBackground))
                                    .cornerRadius(12)
                                    .focused($focusedField, equals: .body)
                                    .scrollContentBackground(.hidden)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                        
                        // Image Selection Card
                        ImageSelectionCard(
                            selectedImage: $viewModel.selectedImage,
                            imageData: viewModel.imageData,
                            onImageSelected: {
                                Task {
                                    await viewModel.loadImage()
                                }
                            },
                            onImageRemoved: {
                                viewModel.selectedImage = nil
                                viewModel.imageData = nil
                            }
                        )
                        
                        // Info Card
                        InfoCard()
                    }
                    .padding()
                }
            }
            .navigationTitle("Yeni Paylaşım")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await viewModel.publish()
                            if viewModel.isPublished {
                                dismiss()
                            }
                        }
                    }) {
                        if viewModel.isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Text("Paylaş")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(viewModel.isLoading || viewModel.title.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.body.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .alert("Hata", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("Tamam", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
            .onAppear {
                // Auto-focus title field
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    focusedField = .title
                }
            }
        }
    }
}

// MARK: - Channel Selection Card
struct ChannelSelectionCard: View {
    @Binding var selectedCity: String
    @Binding var selectedNeighborhood: String
    let availableCities: [City]
    let availableNeighborhoods: [String]
    let onCityChanged: () -> Void
    
    @State private var showCityPicker = false
    @State private var showNeighborhoodPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.red)
                    .font(.title3)
                Text("Konum")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            VStack(spacing: 12) {
                // City Button
                Button(action: {
                    showCityPicker = true
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Şehir")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(selectedCity)
                                .font(.body)
                                .foregroundColor(.primary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                
                // Neighborhood Button
                Button(action: {
                    showNeighborhoodPicker = true
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Mahalle")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(selectedNeighborhood)
                                .font(.body)
                                .foregroundColor(.primary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        .sheet(isPresented: $showCityPicker) {
            CreatePostCityPickerView(selectedCity: $selectedCity, selectedNeighborhood: $selectedNeighborhood, onCityChanged: onCityChanged)
        }
        .sheet(isPresented: $showNeighborhoodPicker) {
            CreatePostNeighborhoodPickerView(selectedNeighborhood: $selectedNeighborhood, neighborhoods: availableNeighborhoods)
        }
    }
}

// MARK: - Category Selection Card
struct CategorySelectionCard: View {
    @Binding var selectedCategory: PostCategory
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "tag.fill")
                    .foregroundColor(.purple)
                    .font(.title3)
                Text("Kategori")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(PostCategory.allCases, id: \.self) { category in
                    CreatePostCategoryButton(
                        category: category,
                        isSelected: selectedCategory == category,
                        action: {
                            withAnimation(.spring(response: 0.3)) {
                                selectedCategory = category
                            }
                        }
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Category Button
struct CreatePostCategoryButton: View {
    let category: PostCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(category.emoji)
                    .font(.system(size: 32))
                
                Text(category.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? Color.blue : Color(.secondarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Image Selection Card
struct ImageSelectionCard: View {
    @Binding var selectedImage: PhotosPickerItem?
    let imageData: Data?
    let onImageSelected: () -> Void
    let onImageRemoved: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "photo.fill")
                    .foregroundColor(.orange)
                    .font(.title3)
                Text("Görsel (Opsiyonel)")
                    .font(.headline)
            }
            
            if let imageData = imageData,
               let uiImage = UIImage(data: imageData) {
                // Show selected image
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 200)
                        .cornerRadius(12)
                        .clipped()
                    
                    Button(action: onImageRemoved) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                            .font(.title3)
                    }
                    .padding(8)
                }
            } else {
                // Show image picker button
                PhotosPicker(
                    selection: $selectedImage,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 32))
                                .foregroundColor(.blue)
                            Text("Görsel Ekle")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 40)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(style: StrokeStyle(lineWidth: 2, dash: [8]))
                            .foregroundColor(.secondary)
                    )
                }
                .onChange(of: selectedImage) { _, _ in
                    onImageSelected()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Info Card
struct InfoCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(.blue)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("İpuçları")
                    .font(.headline)
                
                Text("• Paylaşımlarınız otomatik olarak seçtiğiniz mahallede görünecek")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - City Picker View
struct CreatePostCityPickerView: View {
    @Binding var selectedCity: String
    @Binding var selectedNeighborhood: String
    let onCityChanged: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    let cities = City.turkishCities
    
    var body: some View {
        NavigationView {
            List {
                ForEach(cities) { city in
                    Button(action: {
                        selectedCity = city.name
                        selectedNeighborhood = city.neighborhoods.first ?? "Kadıköy"
                        onCityChanged()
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

// MARK: - Neighborhood Picker View
struct CreatePostNeighborhoodPickerView: View {
    @Binding var selectedNeighborhood: String
    let neighborhoods: [String]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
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
