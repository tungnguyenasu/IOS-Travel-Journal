//
//  ContentView.swift
//  Lab7
//
//  Created by a19589_asu on 11/4/24.
//

import SwiftUI
import SwiftData

// MARK: - Model
struct City: Identifiable, Codable {
    let id = UUID()
    var name: String
    var picture: Data? // Store image data for persistence
    var description: String
}

// MARK: - ViewModel
class CityViewModel: ObservableObject {
    @Published var cities: [City] = []

    init() {
        loadCities()
    }

    func loadCities() {
        // Load cities from SwiftData (Replace with actual SwiftData fetching code)
        // For demonstration, loading empty or initial cities
        cities = [] // or fetch from SwiftData if data is available
    }

    func addCity(name: String, image: Data?, description: String) {
        let newCity = City(name: name, picture: image, description: description)
        cities.append(newCity)
        saveCities()
    }

    func deleteCity(at indexSet: IndexSet) {
        cities.remove(atOffsets: indexSet)
        saveCities()
    }

    private func saveCities() {
        // Save cities to SwiftData (Replace with actual SwiftData saving code)
    }
}

// MARK: - ContentView
struct ContentView: View {
    var body: some View {
        CitiesListView()
    }
}

// MARK: - CitiesListView
struct CitiesListView: View {
    @StateObject private var viewModel = CityViewModel()
    @State private var showingAddCity = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.cities) { city in
                    NavigationLink(destination: CityDetailView(city: city)) {
                        CityRow(city: city)
                    }
                }
                .onDelete(perform: viewModel.deleteCity)
            }
            .navigationTitle("My Travel Journal")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        showingAddCity.toggle()
                    }
                }
            }
            .sheet(isPresented: $showingAddCity) {
                AddCityView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadCities()
            }
        }
    }
}

// MARK: - CityDetailView
struct CityDetailView: View {
    var city: City

    var body: some View {
        VStack {
            if let imageData = city.picture, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "photo")
                    .resizable()
                    .scaledToFit()
            }
            Text(city.name)
                .font(.title)
                .padding()
            Text(city.description)
                .padding()
        }
        .navigationTitle(city.name)
    }
}

// MARK: - CityRow
struct CityRow: View {
    var city: City

    var body: some View {
        HStack {
            if let imageData = city.picture, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
            } else {
                Image(systemName: "photo")
                    .resizable()
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
            }
            Text(city.name)
                .font(.headline)
        }
    }
}

// MARK: - AddCityView
struct AddCityView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: CityViewModel

    @State private var name = ""
    @State private var description = ""
    @State private var selectedImage: UIImage? = nil
    @State private var showingImagePicker = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("City Name", text: $name)
                TextField("Description", text: $description)
                Button("Select Image") {
                    showingImagePicker.toggle()
                }
                if let selectedImage = selectedImage {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .frame(width: 100, height: 100)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .navigationTitle("Add City")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if let selectedImage = selectedImage, let imageData = selectedImage.jpegData(compressionQuality: 0.8) {
                            viewModel.addCity(name: name, image: imageData, description: description)
                        } else {
                            viewModel.addCity(name: name, image: nil, description: description)
                        }
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage)
            }
        }
    }
}

// MARK: - ImagePicker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }
    }
}

#Preview {
    ContentView()
}
