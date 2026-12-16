import SwiftUI
import SwiftData

struct CompareView: View {
    let profile: Profile
    @Environment(\.modelContext) private var context

    @State private var firstPhoto: Photo?
    @State private var secondPhoto: Photo?
    @State private var norwoodStage: NorwoodStage = .stage3
    @State private var mode: CompareMode = .sideBySide
    @State private var overlaySlider: Double = 0.5
    @State private var saved = false
    @State private var showPicker: PickerSlot? = nil

    enum CompareMode: String, CaseIterable {
        case sideBySide = "Side by Side"
        case overlay    = "Overlay"
    }

    enum PickerSlot: Identifiable {
        case first, second
        var id: Self { self }
    }

    var sortedPhotos: [Photo] {
        profile.photos.sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Photo pickers
                HStack(spacing: 16) {
                    photoSlot(label: "Before", photo: firstPhoto) { showPicker = .first }
                    photoSlot(label: "After",  photo: secondPhoto) { showPicker = .second }
                }
                .padding(.horizontal)

                if let first = firstPhoto, let second = secondPhoto {
                    // Mode toggle
                    Picker("Mode", selection: $mode) {
                        ForEach(CompareMode.allCases, id: \.self) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // Comparison display
                    Group {
                        switch mode {
                        case .sideBySide:
                            SideBySideView(first: first, second: second)
                        case .overlay:
                            OverlayView(first: first, second: second, slider: $overlaySlider)
                        }
                    }
                    .frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)

                    // Norwood rating
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Norwood Stage: \(norwoodStage.rawValue)")
                            .font(.headline)
                        Picker("Norwood Stage", selection: $norwoodStage) {
                            ForEach(NorwoodStage.allCases, id: \.self) { stage in
                                Text("Stage \(stage.rawValue)").tag(stage)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal)

                    // Save button
                    Button {
                        saveComparison(first: first, second: second)
                    } label: {
                        Label(saved ? "Saved!" : "Save comparison", systemImage: saved ? "checkmark.circle.fill" : "square.and.arrow.down")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal)
                    .disabled(saved)

                } else {
                    ContentUnavailableView(
                        "Pick two photos",
                        systemImage: "square.split.2x1",
                        description: Text("Choose a \"before\" and an \"after\" photo to compare them.")
                    )
                    .padding(.top, 40)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Compare")
        .sheet(item: $showPicker) { slot in
            PhotoPickerSheet(photos: sortedPhotos, exclude: slot == .first ? secondPhoto : firstPhoto) { photo in
                if slot == .first { firstPhoto = photo } else { secondPhoto = photo }
                saved = false
            }
        }
    }

    private func photoSlot(label: String, photo: Photo?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Group {
                    if let photo, let uiImage = UIImage(data: photo.imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "photo.badge.plus")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 150, height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.3)))

                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }

    private func saveComparison(first: Photo, second: Photo) {
        let comparison = Comparison(norwoodStage: norwoodStage, firstPhoto: first, secondPhoto: second)
        comparison.profile = profile
        context.insert(comparison)
        saved = true
    }
}

// MARK: - Side by side

private struct SideBySideView: View {
    let first: Photo
    let second: Photo

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                photoImage(first).frame(width: geo.size.width / 2)
                photoImage(second).frame(width: geo.size.width / 2)
            }
        }
    }

    func photoImage(_ photo: Photo) -> some View {
        Group {
            if let ui = UIImage(data: photo.imageData) {
                Image(uiImage: ui).resizable().scaledToFill()
            }
        }
        .clipped()
    }
}

// MARK: - Overlay with drag slider

private struct OverlayView: View {
    let first: Photo
    let second: Photo
    @Binding var slider: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // second (after) fills the whole frame
                if let ui = UIImage(data: second.imageData) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }

                // first (before) clipped to the left portion
                if let ui = UIImage(data: first.imageData) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .mask(
                            Rectangle()
                                .frame(width: geo.size.width * slider)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        )
                }

                // Divider handle
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 3, height: geo.size.height)
                    .offset(x: geo.size.width * slider - 1.5)
                    .overlay(
                        Circle()
                            .fill(Color.white)
                            .shadow(radius: 3)
                            .frame(width: 28, height: 28)
                            .offset(x: geo.size.width * slider - 14)
                    )
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let new = value.location.x / geo.size.width
                        slider = min(max(new, 0), 1)
                    }
            )
        }
    }
}

// MARK: - Photo picker sheet

private struct PhotoPickerSheet: View {
    let photos: [Photo]
    let exclude: Photo?
    let onSelect: (Photo) -> Void
    @Environment(\.dismiss) private var dismiss

    var available: [Photo] {
        guard let ex = exclude else { return photos }
        return photos.filter { $0.persistentModelID != ex.persistentModelID }
    }

    var body: some View {
        NavigationStack {
            Group {
                if available.isEmpty {
                    ContentUnavailableView("No photos available", systemImage: "photo.slash")
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                            ForEach(available) { photo in
                                Button {
                                    onSelect(photo)
                                    dismiss()
                                } label: {
                                    VStack(spacing: 4) {
                                        if let ui = UIImage(data: photo.imageData) {
                                            Image(uiImage: ui)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 100, height: 100)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                        }
                                        Text(photo.date, style: .date)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Select photo")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
