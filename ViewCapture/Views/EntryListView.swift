//
//  EntryListView.swift
//  ViewCapture
//

import SwiftData
import SwiftUI

struct EntriesListView: View {
    @Query(sort: \Entry.date, order: .reverse) private var entries: [Entry]  // gets entry objects from SwiftData
    @Binding var showingNewEntry: Bool  // tapping + icon sets true
    @State private var searchText = ""  // empty string in searchbar
    @State private var selectedTag = "All"  // default selected filter
    @Environment(\.modelContext) private var modelContext  // deletes entries when user swipes

    let tags = ["All", "Trip", "Trail", "Viewpoint"]  // filtered tabs for tags

    var filtered: [Entry] {
        entries.filter { entry in
            let matchesTag = selectedTag == "All" || entry.tag == selectedTag
            let matchesSearch =
                searchText.isEmpty
                || entry.title.localizedCaseInsensitiveContains(searchText)
                || entry.notes.localizedCaseInsensitiveContains(searchText)
            return matchesTag && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {  // naviagtion bar at top, new views can be pushed onto
            VStack(spacing: 0) {
                // Tag filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(tags, id: \.self) { tag in
                            Button(tag) {
                                selectedTag = tag
                            }
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                selectedTag == tag
                                    ? Color.green
                                    : Color.secondary.opacity(0.15)
                            )
                            .foregroundColor(
                                selectedTag == tag ? .white : .primary
                            )
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }

                if filtered.isEmpty {  // empty view if no entries match filter
                    ContentUnavailableView(
                        "No Entries Yet",
                        systemImage: "figure.hiking",
                        description: Text("Tap + to add your first entry.")
                    )
                } else {  // shows list of matching entries
                    List {
                        ForEach(filtered) { entry in
                            NavigationLink(
                                destination: EntryDetailView(entry: entry)
                            ) {
                                EntryRowView(entry: entry)
                            }
                            .listRowInsets(
                                EdgeInsets(
                                    top: 8,
                                    leading: 16,
                                    bottom: 8,
                                    trailing: 16
                                )
                            )
                        }
                        .onDelete(perform: deleteEntries)  // swiping to delete on each row of entry
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("My Journal")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search entries...")  // adds iOS search bar that binds to searchText
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingNewEntry = true }) {  // button to add new entry in top right toolbar
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.green)
                    }
                }
            }
        }
    }

    func deleteEntries(at offsets: IndexSet) {  // function when user deletes
        for index in offsets {
            modelContext.delete(filtered[index])  // removes entry from SwiftData database
        }
    }
}
// represents one row in list showing details of one entry
struct EntryRowView: View {
    let entry: Entry

    var body: some View {
        HStack(spacing: 12) {
            // Shows first photo or placeholder
            if let first = entry.photos.first, let img = UIImage(data: first) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.15))
                    .frame(width: 70, height: 70)
                    .overlay(
                        Image(systemName: tagIcon(entry.tag))
                            .font(.title2)
                            .foregroundColor(.secondary)
                    )
            }

            VStack(alignment: .leading, spacing: 5) {  // text shown vertically
                Text(entry.title.isEmpty ? "Untitled" : entry.title)  // untitiled if left blank
                    .font(.headline)
                    .lineLimit(1)

                if !entry.notes.isEmpty {  // shown if user has input description
                    Text(entry.notes)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)  // limits how much is shown
                }

                HStack(spacing: 6) {  // bottom row details showing tag and date
                    Text(entry.tag)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(tagColor(entry.tag).opacity(0.15))
                        .foregroundColor(tagColor(entry.tag))
                        .clipShape(Capsule())

                    Text(
                        entry.date.formatted(date: .abbreviated, time: .omitted)
                    )
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    func tagColor(_ tag: String) -> Color {  // returns color associated with tag
        switch tag {
        case "Trip": return .teal
        case "Trail": return .green
        case "Viewpoint": return .blue
        default: return .purple
        }
    }

    func tagIcon(_ tag: String) -> String {  // returns icon for each case
        switch tag {
        case "Trip": return "figure.walk"
        case "Trail": return "figure.hiking"
        case "Viewpoint": return "binoculars.fill"
        default: return "pencil"
        }
    }
}
