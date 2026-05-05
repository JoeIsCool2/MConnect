//
//  TeammateRequest.swift
//  MConnect
//

import Foundation

struct TeammateRequest: Codable, Identifiable, Equatable, Hashable {
    var id: String
    var authorId: String
    var title: String
    var description: String
    var neededSkills: [String]
    var programTag: Program
    var deadline: Date?
    var contactEmail: String
    var isOpen: Bool
    var postedAt: Date
}
