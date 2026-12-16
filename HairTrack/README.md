# HairTrack: source files

## Set up in Xcode
1. Xcode > File > New > Project > iOS > App. Interface: SwiftUI, Storage: SwiftData. Name it HairTrack.
2. Delete the template files `ContentView.swift`, `Item.swift` and the template `HairTrackApp.swift`.
3. Drag the folders `Models`, `Views`, `Support` and the file `HairTrackApp.swift` from this package into the project (tick "Copy items if needed" and "Create groups").
4. Set the minimum deployment to iOS 17. Run on a simulator.
5. Copy `.gitignore` into the repository root before the first commit.

## Test accounts (debug builds only, from SampleData.swift)
Dr. Weber (doctor) PIN 0000, Alex (patient) PIN 1111, Sam (patient) PIN 2222.
The PIN screen does not check the PIN yet (slice 2).

## Folder map
- `Models/`: data classes (Profile, Photo, DiaryEntry, Comparison, enums)
- `Support/`: Session (who is logged in), PIN hashing, sample data
- `Views/Login/`: profile selection, PIN, new profile
- `Views/Patient/`: tab bar and its screens
- `Views/Doctor/`: patient list, assign, patient PIN gate, read-only view

## Slices (search for `TODO` in the code)
1. NewProfileView: create a profile
2. PinView: real PIN check
3. ImportPhotoView + PatientHomeView: import and timeline
4. DiaryView + DiaryEntryFormView
5. CompareView: side by side, overlay slider, Norwood rating
6. AssignPatientView, PatientGateView, PatientReadOnlyView
7. SettingsView: change PIN, delete profile (cascade)
