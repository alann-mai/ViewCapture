//
//  EntryDetailView.swift
//  ViewCapture
//

import MapKit
import SwiftUI

struct EntryDetailView: View {
    let entry: Entry
    @Environment(\.dismiss) private var dismiss  // closes menu used by Done
    @State private var selectedPhotoIndex = 0  // counter to show what photo is visible
    @State private var showingEdit = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Photo gallery
                    if !entry.photos.isEmpty {
                        TabView(selection: $selectedPhotoIndex) {
                            ForEach(
                                Array(entry.photos.enumerated()),
                                id: \.offset
                            ) { index, data in
                                // if there is something to convert
                                if let img = UIImage(data: data) {  // converts raw Data back into UIImage for display
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 300)
                                        .clipped()
                                        .tag(index)  // page associated with index number
                                }
                            }
                        }
                        .tabViewStyle(.page)  // horizontal swiping between photos
                        .frame(height: 300)

                        // Photo count indicator
                        if entry.photos.count > 1 {
                            HStack {
                                Spacer()
                                Text(
                                    "\(selectedPhotoIndex + 1) / \(entry.photos.count)"
                                )
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.top, 6)
                                Spacer()
                            }
                        }
                    } else {
                        // No photo placeholder
                        Rectangle()
                            .fill(Color.secondary.opacity(0.1))
                            .frame(height: 200)
                            .overlay(
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.on.rectangle")
                                        .font(.largeTitle)
                                        .foregroundColor(.secondary)
                                    Text("No photos added")
                                        .foregroundColor(.secondary)
                                }
                            )
                    }

                    VStack(alignment: .leading, spacing: 20) {  // details below photo
                        // Title + tag + date
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(entry.tag)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(tagColor.opacity(0.15))
                                    .foregroundColor(tagColor)
                                    .clipShape(Capsule())

                                Spacer()

                                Text(
                                    entry.date.formatted(
                                        date: .long,
                                        time: .omitted
                                    )
                                )
                                .font(.caption)
                                .foregroundColor(.secondary)
                            }

                            Text(
                                entry.title.isEmpty
                                    ? "Untitled Entry" : entry.title
                            )  // title in bold text
                            .font(.title2.bold())
                        }

                        Divider()

                        // Notes / description
                        if entry.notes.isEmpty {
                            Text("No description added.")
                                .foregroundColor(.secondary)
                                .italic()
                        } else {
                            Text(entry.notes)
                                .font(.body)
                                .lineSpacing(5)
                        }

                        // Map snippet if location exists
                        if entry.hasLocation {
                            Divider()

                            VStack(alignment: .leading, spacing: 8) {
                                Label(
                                    "Location",
                                    systemImage: "mappin.circle.fill"
                                )
                                .font(.headline)

                                Map(
                                    position: .constant(
                                        .region(
                                            MKCoordinateRegion(  // map on the location
                                                center: entry.coordinate,  // based on coordinate
                                                span: MKCoordinateSpan(
                                                    latitudeDelta: 0.01,
                                                    longitudeDelta: 0.01
                                                )  // how zoomed in, area to show
                                            )
                                        )
                                    )
                                ) {
                                    Marker(
                                        entry.title,
                                        coordinate: entry.coordinate
                                    )  // pin for the location
                                    .tint(tagColor)
                                }
                                .frame(height: 180)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .disabled(true)  // user cannot interact with map
                            }
                        }
                    }
                    .padding()  // adds padding to the section
                }
            }
            .sheet(isPresented: $showingEdit) {  // edit sheet to edit content
                EditEntryView(entry: entry)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        Button("Edit") { showingEdit = true }
                            .foregroundColor(.green)
                        Button("Done") { dismiss() }
                    }
                }
            }
        }
    }

    var tagColor: Color {
        switch entry.tag {
        case "Trip": return .teal
        case "Trail": return .green
        case "Viewpoint": return .blue
        default: return .purple
        }
    }
}
