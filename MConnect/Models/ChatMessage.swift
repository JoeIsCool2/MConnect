//
//  ChatMessage.swift
//  MConnect
//

import Foundation

struct ChatMessage: Codable, Identifiable, Hashable {
    var id: String
    var threadId: String
    var senderId: String
    var senderName: String
    var text: String
    var sentAt: Date
}
