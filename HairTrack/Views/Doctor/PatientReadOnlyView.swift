import SwiftUI

struct PatientReadOnlyView: View {
    let patient: Profile

    var sortedPhotos: [Photo] {
        patient.photos.sorted { $0.date > $1.date }
    }

    var sortedEntries: [DiaryEntry] {
        patient.diaryEntries.sorted { $0.date > $1.date }
    }

    var sortedComparisons: [Comparison] {
        patient.comparisons.sorted { $0.createdAt > $1.createdAt }
    }

    @State private var selectedPhoto: Photo?

    var body: some View {
        List {
            if !sortedPhotos.isEmpty {
                Section("Photos (\(sortedPhotos.count))") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(sortedPhotos) { photo in
                                Button { selectedPhoto = photo } label: {
                                    PhotoThumbView(photo: photo)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            if !sortedEntries.isEmpty {
                Section("Diary") {
                    ForEach(sortedEntries) { entry in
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
                                Text(entry.dose).font(.caption).foregroundStyle(.secondary)
                            }
                            if !entry.notes.isEmpty {
                                Text(entry.notes).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }
                        }
                    }
                }
            }

            if !sortedComparisons.isEmpty {
                Section("Comparisons") {
                    ForEach(sortedComparisons) { comparison in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Norwood Stage \(comparison.norwoodStage.rawValue)")
                                .font(.body.bold())
                            Text(comparison.createdAt, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let first = comparison.firstPhoto, let second = comparison.secondPhoto {
                                HStack(spacing: 8) {
                                    thumbImage(first)
                                    Image(systemName: "arrow.right")
                                        .foregroundStyle(.secondary)
                                    thumbImage(second)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            if sortedPhotos.isEmpty && sortedEntries.isEmpty && sortedComparisons.isEmpty {
                ContentUnavailableView(
                    "No data yet",
                    systemImage: "tray",
                    description: Text("This patient hasn't added any photos or diary entries.")
                )
            }
        }
        .navigationTitle(patient.name)
        .sheet(item: $selectedPhoto) { photo in PhotoDetailView(photo: photo) }
    }

    @ViewBuilder
    private func thumbImage(_ photo: Photo) -> some View {
        if let ui = UIImage(data: photo.imageData) {
            Image(uiImage: ui)
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }
}
