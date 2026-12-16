import SwiftUI
import SwiftData
import PhotosUI

struct ImportPhotoView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let profile: Profile

    @State private var pickerItem: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var date = Date()
    @State private var region: HeadRegion = .hairline
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Photo") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        if let imageData, let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        } else {
                            Label("Choose photo", systemImage: "photo.badge.plus")
                        }
                    }
                }

                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Region", selection: $region) {
                        ForEach(HeadRegion.allCases, id: \.self) { r in
                            Text(r.rawValue.capitalized).tag(r)
                        }
                    }
                }
            }
            .navigationTitle("Import photo")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(imageData == nil || isSaving)
                }
            }
            .onChange(of: pickerItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        imageData = data
                    }
                }
            }
        }
    }

    private func save() {
        guard let imageData else { return }
        isSaving = true
        let photo = Photo(date: date, region: region, imageData: imageData)
        photo.profile = profile
        context.insert(photo)
        dismiss()
    }
}
