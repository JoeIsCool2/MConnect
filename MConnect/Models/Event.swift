//
//  Event.swift
//  MConnect
//

import Foundation

struct Event: Codable, Identifiable, Equatable {
    var id: String
    var title: String
    var date: Date
    var campus: Campus
    var description: String
    /// One line: who the event targets (omit or nil if unknown).
    var audience: String?
    /// Building, room, or on-campus detail beyond `campus` city name.
    var venue: String?
}
