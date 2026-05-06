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
    /// Base64-encoded JPEG embedded in Firestore (Spark-friendly; max doc size 1 MB).
    var imageData: String?
    var projectURL: String?
    var programTag: Program
    var postedAt: Date
}
