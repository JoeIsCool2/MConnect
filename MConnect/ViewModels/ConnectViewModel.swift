//
//  ConnectViewModel.swift
//  MConnect
//

import FirebaseFirestore
import Foundation
import Observation

@MainActor
@Observable
final class ConnectViewModel {
    private let firebase = FirebaseManager.shared

    /// Not observation-tracked — avoids MainActor `deinit` isolation issues with Firestore registrations.
    @ObservationIgnored
    nonisolated(unsafe) private var threadsListener: ListenerRegistration?
    @ObservationIgnored
    nonisolated(unsafe) private var messageListeners: [String: ListenerRegistration] = [:]

    /// Cached program directory fetches for `ProgramMembersView` (session-only; bypass with `forceReload`).
    @ObservationIgnored
    private var programMembersCache: [Program: [AppUser]] = [:]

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

    deinit {
        threadsListener?.remove()
        for (_, reg) in messageListeners {
            reg.remove()
        }
    }

    func load() async {
        guard let userId = firebase.currentUserId else {
            stopRealtimeSubscriptions()
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }

        do {
            try await firebase.syncFirestoreAuthSession()
            currentUser = try await firebase.fetchUser(uid: userId)
            if let program = currentUser?.program {
                _ = try await firebase.ensureMyProgramRoom(for: userId, program: program)
            }
            notificationPreferences = await firebase.fetchNotificationPreferences(for: userId)
        } catch {
            mapError(error)
        }

        startThreadsListener(for: userId)
    }

    func messages(for threadId: String) -> [ChatMessage] {
        messagesByThreadId[threadId, default: []]
    }

    func loadMessages(for threadId: String) async {
        guard let userId = firebase.currentUserId else { return }
        try? await firebase.syncFirestoreAuthSession()
        beginMessagesListener(for: threadId)
        await firebase.markThreadRead(threadId: threadId, userId: userId)
    }

    func sendMessage(text: String, threadId: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard firebase.currentUserId != nil else { return }
        do {
            _ = try await firebase.sendChatMessage(threadId: threadId, text: text)
        } catch {
            mapError(error)
        }
    }

    func openDirectThread(with otherUserId: String, post: ChatPostContext?) async -> ChatThread? {
        guard firebase.currentUserId != nil else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return nil
        }
        do {
            let thread = try await firebase.ensureDirectThread(otherUserId: otherUserId, post: post)
            return thread
        } catch {
            mapError(error)
            return nil
        }
    }

    func openProgramThread(for program: Program) async -> ChatThread? {
        guard let userId = firebase.currentUserId else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return nil
        }
        do {
            let thread = try await firebase.ensureMyProgramRoom(for: userId, program: program)
            return thread
        } catch {
            mapError(error)
            return nil
        }
    }

    /// Stops realtime message replay for `threadId` (e.g. when leaving `ChatThreadView`).
    func endMessagesListener(for threadId: String) {
        messageListeners[threadId]?.remove()
        messageListeners[threadId] = nil
    }

    func usersInProgram(_ program: Program, forceReload: Bool = false) async -> [AppUser] {
        if !forceReload, let cached = programMembersCache[program] {
            return cached
        }
        do {
            let list = try await firebase.fetchUsersInProgram(program)
            programMembersCache[program] = list
            return list
        } catch {
            mapError(error)
            return []
        }
    }

    func programMemberCounts() async -> [Program: Int] {
        do {
            return try await firebase.userCountsByProgram()
        } catch {
            mapError(error)
            return [:]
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

    private func startThreadsListener(for userId: String) {
        threadsListener?.remove()
        threadsListener = firebase.observeChatThreads(for: userId) { [weak self] updated in
            Task { @MainActor in
                self?.threads = updated
            }
        }
    }

    private func beginMessagesListener(for threadId: String) {
        guard messageListeners[threadId] == nil else { return }
        let reg = firebase.observeChatMessages(threadId: threadId) { [weak self] messages in
            Task { @MainActor in
                self?.messagesByThreadId[threadId] = messages
            }
        }
        messageListeners[threadId] = reg
    }

    private func stopRealtimeSubscriptions() {
        threadsListener?.remove()
        threadsListener = nil
        for (_, reg) in messageListeners {
            reg.remove()
        }
        messageListeners.removeAll()
        threads = []
        messagesByThreadId = [:]
    }

    private func mapError(_ error: Error) {
        if let appError = error as? AppError {
            errorMessage = appError.localizedDescription
        } else {
            errorMessage = error.localizedDescription
        }
    }
}
