//
//  JobListing.swift
//  MConnect
//

import Foundation

struct JobListing: Codable, Identifiable, Equatable, Hashable {
    var id: String
    var authorId: String
    var title: String
    var role: String
    var company: String
    var location: String
    var programTag: Program
    var description: String
    var contactEmail: String
    var deadline: Date?
    var postedAt: Date
}
