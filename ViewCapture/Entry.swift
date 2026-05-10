//
//  Entry.swift
//  ViewCapture
//

import CoreLocation  // Provides CLLocationCoordinate2D (GPS coords)
import Foundation  // allows UUID, Date, ect...
import SwiftData  // Apple's framework to save data locally

@Model  // SwiftData, class saved, entry created is stored on the device as a row in a SQLite database
class Entry {
    var id: UUID  // unique identifier so SwiftData can tell it apart
    var title: String
    var notes: String
    var date: Date
    var tag: String
    var latitude: Double
    var longitude: Double
    var photos: [Data]  // array of photos stored as raw data, user selected photos are converted to Data, SwiftData can store directly into the database

    // constructor creates new Entry with default values
    init(
        title: String = "",
        notes: String = "",
        date: Date = .now,
        tag: String = "Trip",
        latitude: Double = 0,
        longitude: Double = 0,
        photos: [Data] = []
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.date = date
        self.tag = tag
        self.latitude = latitude
        self.longitude = longitude
        self.photos = photos
    }

    // computed var that combines lat + long into CLLC2D, a type that MapKit uses to place pins
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    // checks if user has set location
    var hasLocation: Bool {
        latitude != 0 || longitude != 0
    }
}
