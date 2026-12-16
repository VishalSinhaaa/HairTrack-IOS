import SwiftUI
import SwiftData

struct PatientHomeView: View {
    let profile: Profile
    @State private var showImport = false
    @State private var showDiaryForm = false
    @State private var selectedPhoto: Photo?

    var sortedPhotos: [Photo] {
        profile.photos.sorted { $0.date > $1.date }
    }

    var recentDiaryEntries: [DiaryEntry] {
        profile.diaryEntries.sorted { $0.date > $1.date }.prefix(3).map { $0 }
    }

    var body: some View {
        List {
            Section("Quick actions") {
                Button {
                    showImport = true
                } label: {
                    Label("Import photo", systemImage: "photo.badge.plus")
                }
                Button {
                    showDiaryForm = true
                } label: {
                    Label("Add diary entry", systemImage: "plus.circle")
                }
            }

            if !sortedPhotos.isEmpty {
                Section("Photos") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(sortedPhotos) { photo in
                                Button {
                                    selectedPhoto = photo
                                } label: {
                                    PhotoThumbView(photo: photo)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            if !recentDiaryEntries.isEmpty {
                Section("Recent diary entries") {
                    ForEach(recentDiaryEntries) { entry in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Label(entry.name, systemImage: entry.type == .medication ? "pills" : "wand.and.stars")
                                    .font(.body)
                                Spacer()
                                Text(entry.date, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if !entry.dose.isEmpty {
                                Text(entry.dose)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            if sortedPhotos.isEmpty && recentDiaryEntries.isEmpty {
                Section {
                    ContentUnavailableView(
                        "Nothing here yet",
                        systemImage: "photo.on.rectangle.angled",
                        description: Text("Import your first photo or add a diary entry to get started.")
                    )
                }
            }
        }
        .navigationTitle(profile.name)
        .sheet(isPresented: $showImport) { ImportPhotoView(profile: profile) }
        .sheet(isPresented: $showDiaryForm) { DiaryEntryFormView(profile: profile) }
        .sheet(item: $selectedPhoto) { photo in PhotoDetailView(photo: photo) }
    }
}

struct PhotoThumbView: View {
    let photo: Photo

    var body: some View {
        VStack(spacing: 4) {
            if let uiImage = UIImage(data: photo.imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 90, height: 90)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            Text(photo.region.rawValue.capitalized)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(photo.date, style: .date)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

struct PhotoDetailView: View {
    let photo: Photo
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                if let uiImage = UIImage(data: photo.imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .padding()
                }
                VStack(alignment: .leading, spacing: 8) {
                    Label(photo.region.rawValue.capitalized, systemImage: "mappin")
                    Label(photo.date.formatted(date: .long, time: .omitted), systemImage: "calendar")
                }
                .padding()
            }
            .navigationTitle("Photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
