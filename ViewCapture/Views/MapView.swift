//
//  MapView.swift
//  ViewCapture
//

import MapKit  // Apple mapping framework
import SwiftData
import SwiftUI

struct MapTabView: View {
    @Query private var entries: [Entry]  // fetches entry objects from SwiftData database,
    // new entry udates this array and map re-renders
    @Binding var showingNewEntry: Bool
    @State private var selectedEntry: Entry?  // tapped pin shows popup card
    @State private var position: MapCameraPosition = .automatic  // inital position of map location

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // MapKit view, position updates position
            // selectedEntry updates variable when pin is selected
            Map(position: $position, selection: $selectedEntry) {
                // Entry pins - loops through entries with location --> places a pin for each
                ForEach(entries.filter { $0.hasLocation }) { entry in
                    // Annotation places Swift UI view at GPS coord
                    Annotation(
                        entry.title,
                        coordinate: entry.coordinate,
                        anchor: .bottom
                    ) {
                        PinView(
                            entry: entry,
                            isSelected: selectedEntry?.id == entry.id
                        )
                        .onTapGesture {
                            selectedEntry = entry
                        }
                    }
                }
            }
            // 3D elevation
            .mapStyle(.standard(elevation: .realistic))
            .mapControls {
                MapCompass()
                MapScaleView()
            }
            .ignoresSafeArea(edges: .bottom)  // map extend
            .sheet(item: $selectedEntry) { entry in
                EntryDetailView(entry: entry)
            }

            // Add button
            if selectedEntry == nil {
                Button(action: { showingNewEntry = true }) {
                    Image(systemName: "plus")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.green)
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 30)
            }
        }
    }
}

struct PinView: View {
    let entry: Entry  // entry of the pin
    let isSelected: Bool

    var tagColor: Color {  // color of pin based on tag
        switch entry.tag {  // checks value against multiple
        case "Trail": return .green
        case "Viewpoint": return .blue
        case "Trip": return .teal
        default: return .purple
        }
    }

    var body: some View {
        ZStack {  // zstack --> icon is on top of circle
            Circle()
                .fill(tagColor)
                .frame(
                    width: isSelected ? 44 : 36,
                    height: isSelected ? 44 : 36
                )
                .shadow(radius: isSelected ? 6 : 3)
            Image(systemName: tagIcon)  // icon changes based on tag
                .font(.system(size: isSelected ? 18 : 14))
                .foregroundColor(.white)
        }
    }

    var tagIcon: String {
        switch entry.tag {
        case "Trail": return "figure.hiking"
        case "Viewpoint": return "binoculars.fill"
        case "Trip": return "figure.walk"
        default: return "pencil"
        }
    }
}
