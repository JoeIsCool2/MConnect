//
//  CompletedProject.swift
//  MConnect
//

import Foundation

struct CompletedProject: Codable, Identifiable, Equatable, Hashable {
    var id: String
    var authorId: String
    var title: String
    var description: String
    var toolsUsed: [String]
    var imageURL: String?
    var projectURL: String?
    var programTag: Program
    var postedAt: Date
}
