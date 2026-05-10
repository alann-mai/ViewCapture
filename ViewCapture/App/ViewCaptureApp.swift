//
//  ViewCaptureApp.swift
//  ViewCapture
//

import SwiftData
import SwiftUI

@main
struct ViewCaptureApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // SwiftData will create a local database that stores Entry objects, persists between app launches
        // database is accessed by @Environment
        .modelContainer(for: Entry.self)
    }
}
