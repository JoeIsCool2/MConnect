//
//  ConnectViewModel.swift
//  MConnect
//

import Foundation
import Observation

@MainActor
@Observable
final class ConnectViewModel {
    private let firebase = FirebaseManager.shared

    var currentUser: AppUser?
    var threads: [ChatThread] = []
    var messagesByThreadId: [String: [ChatMessage]] = [:]
    var notificationPreferences: NotificationPreferences = .default(for: nil)
    var isLoading = false
    var errorMessage: String?

    var myProgramThread: ChatThread? {
        guard let program = currentUser?.program else { return nil }
        return threads.first { $0.kind == .program && $0.programTag == program }
    }

    var directThreads: [ChatThread] {
        threads
            .filter { $0.kind == .direct }
            .sorted { $0.lastMessageAt > $1.lastMessageAt }
    }

    func load() async {
        guard let userId = firebase.currentUserId else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }

        do {
            currentUser = try await firebase.fetchUser(uid: userId)
            if let program = currentUser?.program {
                _ = try await firebase.ensureMyProgramRoom(for: userId, program: program)
            }
            threads = try await firebase.fetchChatThreads(for: userId)
            for thread in threads {
                messagesByThreadId[thread.id] = try await firebase.fetchChatMessages(threadId: thread.id)
            }
            notificationPreferences = await firebase.fetchNotificationPreferences(for: userId)
        } catch {
            mapError(error)
        }
    }

    func messages(for threadId: String) -> [ChatMessage] {
        messagesByThreadId[threadId, default: []]
    }

    func loadMessages(for threadId: String) async {
        guard let userId = firebase.currentUserId else { return }
        do {
            messagesByThreadId[threadId] = try await firebase.fetchChatMessages(threadId: threadId)
            await firebase.markThreadRead(threadId: threadId, userId: userId)
            threads = try await firebase.fetchChatThreads(for: userId)
        } catch {
            mapError(error)
        }
    }

    func sendMessage(text: String, threadId: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard let userId = firebase.currentUserId else { return }
        do {
            _ = try await firebase.sendChatMessage(threadId: threadId, text: text)
            messagesByThreadId[threadId] = try await firebase.fetchChatMessages(threadId: threadId)
            threads = try await firebase.fetchChatThreads(for: userId)
        } catch {
            mapError(error)
        }
    }

    func openDirectThread(with otherUserId: String, post: ChatPostContext?) async -> ChatThread? {
        guard let userId = firebase.currentUserId else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return nil
        }
        do {
            let thread = try await firebase.ensureDirectThread(otherUserId: otherUserId, post: post)
            messagesByThreadId[thread.id] = try await firebase.fetchChatMessages(threadId: thread.id)
            threads = try await firebase.fetchChatThreads(for: userId)
            return thread
        } catch {
            mapError(error)
            return nil
        }
    }

    func usersInProgram(_ program: Program) async -> [AppUser] {
        do {
            return try await firebase.fetchUsersInProgram(program)
        } catch {
            mapError(error)
            return []
        }
    }

    func setProgramPostNotifications(_ enabled: Bool) async {
        guard let userId = firebase.currentUserId else { return }
        notificationPreferences.notifyForFollowedProgramPosts = enabled
        await firebase.saveNotificationPreferences(notificationPreferences, for: userId)
    }

    func setMessageNotifications(_ enabled: Bool) async {
        guard let userId = firebase.currentUserId else { return }
        notificationPreferences.notifyForMessages = enabled
        await firebase.saveNotificationPreferences(notificationPreferences, for: userId)
    }

    func toggleFollowedProgram(_ program: Program) async {
        guard let userId = firebase.currentUserId else { return }
        if notificationPreferences.followedPrograms.contains(program) {
            notificationPreferences.followedPrograms.removeAll(where: { $0 == program })
        } else {
            notificationPreferences.followedPrograms.append(program)
        }
        await firebase.saveNotificationPreferences(notificationPreferences, for: userId)
    }

    func simulateFollowedProgramPostNotification() async {
        guard let userId = firebase.currentUserId else { return }
        await firebase.simulateFollowedProgramPostAlert(for: userId)
    }

    private func mapError(_ error: Error) {
        if let appError = error as? AppError {
            errorMessage = appError.localizedDescription
        } else {
            errorMessage = error.localizedDescription
        }
    }
}
