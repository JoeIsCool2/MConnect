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
}
