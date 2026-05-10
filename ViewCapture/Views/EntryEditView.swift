//
//  EntryEditView.swift
//  ViewCapture
//

import MapKit
import PhotosUI  // native iOS photo library picker
import SwiftUI

struct EditEntryView: View {
    @Bindable var entry: Entry  // persists immediately as links the entry in database, any change is updated
    @Environment(\.dismiss) private var dismiss  // when done is tapped, closes sheet

    @State private var selectedPhotos: [PhotosPickerItem] = []  // photos are held to be converted to Data
    @State private var showingMapPicker = false

    let tags = ["Trip", "Trail", "Viewpoint"]  // options shown to be picked

    var body: some View {
        NavigationStack {
            Form {
                // Title
                Section("Title") {
                    TextField("Title", text: $entry.title)  // binding to SwiftData
                }

                // Category
                Section("Category") {
                    Picker("Category", selection: $entry.tag) {
                        ForEach(tags, id: \.self) { t in
                            Label(t, systemImage: tagIcon(t)).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)  // labels spread out
                }

                // Date
                Section("Date") {
                    DatePicker(
                        "Entry Date",
                        selection: $entry.date,
                        displayedComponents: [.date]
                    )  // shows calendar grid, $entry.date allows saving to SwiftData
                    .datePickerStyle(.graphical)
                    .tint(.green)
                }

                // Photos
                Section("Photos") {
                    if !entry.photos.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {  // photos shown in horizontal scroll view
                            HStack(spacing: 10) {
                                ForEach(
                                    Array(entry.photos.enumerated()),
                                    id: \.offset
                                ) { index, data in  // loop through photos with index
                                    if let img = UIImage(data: data) {
                                        ZStack(alignment: .topTrailing) {
                                            Image(uiImage: img)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 90, height: 90)
                                                .clipShape(
                                                    RoundedRectangle(
                                                        cornerRadius: 10
                                                    )
                                                )

                                            Button(action: {
                                                entry.photos.remove(at: index)
                                            }) {  // x button overlaid on top-right of each photo to remove photo
                                                Image(
                                                    systemName:
                                                        "xmark.circle.fill"
                                                )
                                                .foregroundColor(.white)
                                                .background(
                                                    Color.black.opacity(0.5)
                                                )
                                                .clipShape(Circle())
                                            }
                                            .offset(x: 4, y: -4)  // corner of photo
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    PhotosPicker(
                        selection: $selectedPhotos,
                        maxSelectionCount: 10,
                        matching: .images
                    ) {  // opens iOS photo library
                        Label(
                            "Add More Photos",
                            systemImage: "photo.badge.plus"
                        )
                    }
                    .onChange(of: selectedPhotos) { _, newItems in
                        Task {
                            for item in newItems {
                                if let data = try? await item.loadTransferable(
                                    type: Data.self
                                ) {  // converts image to Data
                                    entry.photos.append(data)
                                }
                            }
                            selectedPhotos = []  // clears the selectedPhotos for next use
                        }
                    }
                }

                // Description
                Section("Description") {
                    TextEditor(text: $entry.notes)
                        .frame(minHeight: 120)
                }

                // Location
                Section("Location") {
                    Button(action: { showingMapPicker = true }) {
                        if entry.hasLocation {  // shows coordinates
                            Label(
                                "Lat: \(String(format: "%.4f", entry.latitude)), Lon: \(String(format: "%.4f", entry.longitude))",
                                systemImage: "mappin.circle.fill"
                            )
                            .foregroundColor(.green)
                        } else {
                            Label(
                                "Pick location on map",
                                systemImage: "mappin.and.ellipse"
                            )
                        }
                    }

                    if entry.hasLocation {  // if there is location, remove button
                        Button(role: .destructive) {  //coordinates put to 0, no location for hasLocation
                            entry.latitude = 0
                            entry.longitude = 0
                        } label: {
                            Label(
                                "Remove Location",
                                systemImage: "mappin.slash"
                            )
                        }
                    }
                }
            }
            .navigationTitle("Edit Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }  // done closes sheet, changes saved with Bindable
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showingMapPicker) {  // sheet brought up to select location
                MapPickerView(
                    coordinate: Binding(
                        get: {
                            entry.hasLocation ? entry.coordinate : nil
                        },
                        set: { newCoord in  // gets new selected coordinate, save in entry
                            if let coord = newCoord {
                                entry.latitude = coord.latitude
                                entry.longitude = coord.longitude
                            }
                        }
                    )
                )
            }
        }
    }

    func tagIcon(_ tag: String) -> String {
        switch tag {
        case "Trail": return "figure.hiking"
        case "Viewpoint": return "binoculars.fill"
        case "Trip": return "figure.walk"
        default: return "pencil"
        }
    }
}
