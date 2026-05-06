//
//  ChatThread.swift
//  MConnect
//

import Foundation

enum ChatThreadKind: String, Codable, Hashable {
    case direct
    case program
}

struct ChatPostContext: Codable, Hashable {
    var postId: String
    /// "job" | "project" | "teammate" | "meetup"
    var postType: String
    var postTitle: String
    var postSubtitle: String
}

struct ChatThread: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var kind: ChatThreadKind
    var participantIds: [String]
    var programTag: Program?
    var lastMessageAt: Date
    var unreadCountByUserId: [String: Int]
    /// Brief preview for inbox rows (Firestore denormalized on send).
    var lastMessagePreview: String? = nil
    /// When set, DM was opened from a Discover post; show pinned context in the thread.
    var pinnedPost: ChatPostContext?
}
