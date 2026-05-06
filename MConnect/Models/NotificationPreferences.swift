//
//  NotificationPreferences.swift
//  MConnect
//

import Foundation

struct NotificationPreferences: Codable {
    var notifyForFollowedProgramPosts: Bool
    var notifyForMessages: Bool
    var followedPrograms: [Program]

    static func `default`(for program: Program?) -> NotificationPreferences {
        NotificationPreferences(
            notifyForFollowedProgramPosts: true,
            notifyForMessages: true,
            followedPrograms: program.map { [$0] } ?? []
        )
    }
}
