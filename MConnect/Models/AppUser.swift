//
//  AppUser.swift
//  MConnect
//

import Foundation

struct AppUser: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var email: String
    var program: Program
    var skills: [String]
    var bio: String
    var profileImageURL: String?
}
