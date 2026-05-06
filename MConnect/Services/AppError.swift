//
//  AppError.swift
//  MConnect
//

import Foundation

enum AppError: LocalizedError, Equatable {
    case invalidEmailDomain
    case notAuthenticated
    case imageEncodingFailed
    case uploadFailed(String)
    case firestore(String)
    case auth(String)
    case decodingFailed(String)
    /// Poster’s Firestore profile doc is missing (DM threads need a named peer).
    case chatPeerUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidEmailDomain:
            return "Only @mtech.edu or @stu.mtec.edu email addresses are allowed."
        case .notAuthenticated:
            return "You must be signed in."
        case .imageEncodingFailed:
            return "Could not prepare the image for upload."
        case .uploadFailed(let message):
            return "Upload failed: \(message)"
        case .firestore(let message):
            return "Database error: \(message)"
        case .auth(let message):
            return "Authentication error: \(message)"
        case .decodingFailed(let message):
            return "Could not read data: \(message)"
        case .chatPeerUnavailable:
            return "This poster doesn’t have a profile in the directory yet."
        }
    }
}
