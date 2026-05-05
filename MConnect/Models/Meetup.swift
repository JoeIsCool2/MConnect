//
//  Meetup.swift
//  MConnect
//

import Foundation

struct Meetup: Codable, Identifiable, Equatable, Hashable {
    var id: String
    var authorId: String
    var title: String
    var description: String
    var location: String
    var date: Date
    var programTag: Program
    var contactEmail: String
    var postedAt: Date
}
