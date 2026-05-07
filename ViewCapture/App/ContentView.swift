//
//  ContentView.swift
//  ViewCapture
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var showingNewEntry = false
    @State private var selectedTab = 0
    
    var body: some View {
        // bottom naviagation bar
        TabView(selection: $selectedTab) {
            MapTabView(showingNewEntry: $showingNewEntry)
                .tabItem {
                        Label("Map", systemImage: "map.fill")
                    }
                    .tag(0)
            EntriesListView(showingNewEntry: $showingNewEntry)
                .tabItem {
                    Label("Journal", systemImage: "book.fill")
                }
                .tag(1)
        }
        // sheet slides up from bottom whenever new entry button is clicked
        .sheet(isPresented: $showingNewEntry) {
            NewEntryView()
        }
        }
    }
