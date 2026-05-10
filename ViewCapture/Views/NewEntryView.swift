//
//  NewEntryView.swift
//  ViewCapture
//

import MapKit
import PhotosUI  // native iOS photo library picker
import SwiftData
import SwiftUI

struct NewEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext  // SwiftData database, new Entry is inserted when save is clicked
    // default categories
    @State private var title = ""
    @State private var notes = ""
    @State private var tag = "Trip"
    @State private var selectedPhotos: [PhotosPickerItem] = []  // temp
    @State private var photoData: [Data] = []  // converted to save
    @State private var showingMapPicker = false
    @State private var entryDate: Date = .now
    @State private var pickedCoord: CLLocationCoordinate2D?  // coordinate from map picker

    let tags = ["Trip", "Trail", "Viewpoint"]

    var body: some View {
        NavigationStack {
            Form {
                // Title
                Section("Title") {
                    TextField("Title", text: $title)
                }
                // Date
                Section("Date") {
                    DatePicker(
                        "Entry Date",
                        selection: $entryDate,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.graphical)  // calendar picker for date
                    .tint(.green)
                }
                // Tag
                Section("Category") {
                    Picker("Category", selection: $tag) {
                        ForEach(tags, id: \.self) { t in
                            Label(t, systemImage: tagIcon(t)).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)  // pickerstyle on how it is presented, tags for category
                }

                // Photos
                Section("Photos") {
                    if !photoData.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {  // photos picked shown in horizontal scroll row
                            HStack(spacing: 10) {
                                ForEach(
                                    Array(photoData.enumerated()),
                                    id: \.offset
                                ) { index, data in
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
                                                photoData.remove(at: index)
                                            }) {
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
                                            .offset(x: 4, y: -4)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    // iOS photo library
                    PhotosPicker(
                        selection: $selectedPhotos,
                        maxSelectionCount: 10,
                        matching: .images
                    ) {
                        Label("Add Photos", systemImage: "photo.badge.plus")
                    }
                    .onChange(of: selectedPhotos) { _, newItems in
                        Task {  // loads photos picked
                            for item in newItems {
                                // await used to convert so UI is not frozen
                                if let data = try? await item.loadTransferable(
                                    type: Data.self
                                ) {  // Data = raw Data
                                    photoData.append(data)
                                }
                            }
                            selectedPhotos = []  // reset after loading, empty/clears it
                        }
                    }
                }

                // Notes / Description
                Section("Description") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 120)
                }

                // Location
                Section("Location") {
                    Button(action: { showingMapPicker = true }) {  // opens mappicker view as a sheet
                        if let coord = pickedCoord {
                            Label(
                                "Lat: \(String(format: "%.4f", coord.latitude)), Lon: \(String(format: "%.4f", coord.longitude))",
                                systemImage: "mappin.circle.fill"
                            )
                            .foregroundColor(.green)
                        } else {
                            Label(
                                "Pick location on map",
                                systemImage: "mappin.and.ellipse"
                            )  // prompt to pick on open
                        }
                    }
                }
            }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }  // cancels and closes sheet
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveEntry() }
                        .fontWeight(.semibold)
                        .disabled(title.isEmpty)  // if there is no title then the save is not avaliable
                }
            }
            .sheet(isPresented: $showingMapPicker) {
                MapPickerView(coordinate: $pickedCoord)  // pickedCoord is binding, MapPickerView can send back selected coord
            }
        }
    }

    func saveEntry() {  // creates new Entry from local @State values at time of writing, into SwiftData
        let entry = Entry(
            title: title,
            notes: notes,
            date: entryDate,  // <-- was .now before
            tag: tag,
            latitude: pickedCoord?.latitude ?? 0,
            longitude: pickedCoord?.longitude ?? 0,
            photos: photoData
        )
        modelContext.insert(entry)
        dismiss()  // dismisses sheet
    }

    func tagIcon(_ tag: String) -> String {
        switch tag {
        case "Trip": return "figure.walk"
        case "Trail": return "figure.hiking"
        case "Viewpoint": return "binoculars.fill"
        default: return "pencil"
        }
    }
}

// Map picker for manually placing a pin
struct MapPickerView: View {  // fullscreen, allows pin to pick GPS location on map for entry
    @Binding var coordinate: CLLocationCoordinate2D?  // chosen coordinate
    @Environment(\.dismiss) private var dismiss

    @State private var position: MapCameraPosition = .automatic  // automatic is default world view
    @State private var pickedCoord: CLLocationCoordinate2D?  // state saves tapped location locally until confirmed

    var body: some View {
        NavigationStack {
            ZStack {
                MapReader { proxy in  // screen taps (CGPoint which is x,y values) converted to coordinates
                    Map(position: $position) {
                        UserAnnotation()
                        if let coord = pickedCoord {
                            Marker("Selected", coordinate: coord)
                                .tint(.green)
                        }
                    }
                    .mapControls {
                        MapCompass()
                        MapScaleView()
                    }
                    .ignoresSafeArea()  // map fills screen
                    .onTapGesture { screenPoint in
                        if let coord = proxy.convert(screenPoint, from: .local)
                        {  // proxy.convert changes to GPS coordinate
                            pickedCoord = coord  // proxy translates point of screen pixels to coordinates on the map
                        }
                    }
                }

                // Instruction banner at top
                VStack {
                    Text("Tap anywhere on the map to drop a pin")
                        .font(.subheadline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.regularMaterial)
                        .clipShape(Capsule())
                        .shadow(radius: 3)
                        .padding(.top, 12)
                    Spacer()
                }
            }
            .navigationTitle("Pick Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Confirm") {
                        coordinate = pickedCoord
                        dismiss()
                    }
                    .disabled(pickedCoord == nil)  // cannot confirm until location is tapped
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
