//
//  FirebaseManager.swift
//  MConnect
//

import FirebaseAuth
import FirebaseFirestore
import Foundation
import OSLog
import UIKit

typealias AuthStateDidChangeListenerHandle = FirebaseAuth.AuthStateDidChangeListenerHandle

private enum FirestoreLog {
    static let firestore = Logger(subsystem: "MConnect", category: "Firestore")
}

final class FirebaseManager {
    static let shared = FirebaseManager()

    static let allowedEmailSuffixes = ["@mtech.edu", "@stu.mtec.edu"]

    private let auth: Auth
    private let db: Firestore
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private enum Collections {
        static let users = "users"
        static let jobs = "jobs"
        static let projects = "projects"
        static let teammateRequests = "teammateRequests"
        static let meetups = "meetups"
        static let events = "events"
        static let chatThreads = "chatThreads"
        static let notificationPreferences = "notificationPreferences"
    }

    private init() {
        auth = Auth.auth()
        db = Firestore.firestore()
        encoder = JSONEncoder()
        decoder = JSONDecoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        decoder.dateDecodingStrategy = .millisecondsSince1970
    }

    func isMtechEmail(_ email: String) -> Bool {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return Self.allowedEmailSuffixes.contains { normalized.hasSuffix($0) }
    }

    private func requireMtechEmail(_ email: String) throws {
        guard isMtechEmail(email) else { throw AppError.invalidEmailDomain }
    }

    // MARK: - Auth

    func signUp(email: String, password: String) async throws {
        try requireMtechEmail(email)
        _ = try await auth.createUser(withEmail: email.lowercased(), password: password)
    }

    func signIn(email: String, password: String) async throws {
        try requireMtechEmail(email)
        _ = try await auth.signIn(withEmail: email.lowercased(), password: password)
    }

    func signOut() throws {
        try auth.signOut()
    }

    var currentUserId: String? { auth.currentUser?.uid }

    var currentUserEmail: String? { auth.currentUser?.email }

    /// Ensures Firebase Auth has provided an ID token to this process so Firestore rules see `request.auth`.
    func syncFirestoreAuthSession() async throws {
        guard let user = auth.currentUser else { throw AppError.notAuthenticated }
        _ = try await user.getIDToken()
    }

    func addAuthStateListener(_ handler: @escaping (String?) -> Void) -> AuthStateDidChangeListenerHandle {
        auth.addStateDidChangeListener { _, user in
            handler(user?.uid)
        }
    }

    func removeAuthStateListener(_ handle: AuthStateDidChangeListenerHandle) {
        auth.removeStateDidChangeListener(handle)
    }

    // MARK: - Users

    func fetchUser(uid: String) async throws -> AppUser? {
        if auth.currentUser != nil {
            try await syncFirestoreAuthSession()
        }
        let snap = try await db.collection(Collections.users).document(uid).getDocument()
        guard let data = snap.data() else { return nil }
        return try decode(data: data, as: AppUser.self, fallbackId: uid)
    }

    func saveUser(_ user: AppUser, uid: String) async throws {
        try await syncFirestoreAuthSession()
        var toSave = user
        toSave.id = uid
        try await db.collection(Collections.users).document(uid).setData(encode(toSave), merge: true)
    }

    // MARK: - Jobs

    func createJob(_ job: JobListing) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newJob = job
        newJob.id = id
        newJob.authorId = uid
        try await db.collection(Collections.jobs).document(id).setData(encode(newJob))
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newJob.title,
            program: newJob.programTag,
            category: "Shared opening"
        )
        return id
    }

    func fetchJobs() async throws -> [JobListing] {
        try await syncFirestoreAuthSession()
        let query = try await db.collection(Collections.jobs).order(by: "postedAt", descending: true).getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: JobListing.self, fallbackId: $0.documentID) }
    }

    func fetchJobsByAuthor(_ authorId: String) async throws -> [JobListing] {
        try await syncFirestoreAuthSession()
        let query = try await db.collection(Collections.jobs)
            .whereField("authorId", isEqualTo: authorId)
            .order(by: "postedAt", descending: true)
            .getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: JobListing.self, fallbackId: $0.documentID) }
    }

    // MARK: - Completed projects

    func createProject(_ project: CompletedProject) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newProject = project
        newProject.id = id
        newProject.authorId = uid
        try await db.collection(Collections.projects).document(id).setData(encode(newProject))
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newProject.title,
            program: newProject.programTag,
            category: "Project"
        )
        return id
    }

    func fetchProjects() async throws -> [CompletedProject] {
        try await syncFirestoreAuthSession()
        let query = try await db.collection(Collections.projects).order(by: "postedAt", descending: true).getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: CompletedProject.self, fallbackId: $0.documentID) }
    }

    func fetchProjectsByAuthor(_ authorId: String) async throws -> [CompletedProject] {
        try await syncFirestoreAuthSession()
        let query = try await db.collection(Collections.projects)
            .whereField("authorId", isEqualTo: authorId)
            .order(by: "postedAt", descending: true)
            .getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: CompletedProject.self, fallbackId: $0.documentID) }
    }

    // MARK: - Teammate requests

    func createTeammateRequest(_ request: TeammateRequest) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newRequest = request
        newRequest.id = id
        newRequest.authorId = uid
        newRequest.isOpen = true
        try await db.collection(Collections.teammateRequests).document(id).setData(encode(newRequest))
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newRequest.title,
            program: newRequest.programTag,
            category: "Teammate request"
        )
        return id
    }

    func fetchTeammateRequests() async throws -> [TeammateRequest] {
        try await syncFirestoreAuthSession()
        let query = try await db.collection(Collections.teammateRequests)
            .whereField("isOpen", isEqualTo: true)
            .order(by: "postedAt", descending: true)
            .getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: TeammateRequest.self, fallbackId: $0.documentID) }
    }

    func fetchTeammateRequestsByAuthor(_ authorId: String) async throws -> [TeammateRequest] {
        let query = try await db.collection(Collections.teammateRequests)
            .whereField("authorId", isEqualTo: authorId)
            .order(by: "postedAt", descending: true)
            .getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: TeammateRequest.self, fallbackId: $0.documentID) }
    }

    // MARK: - Meetups

    func createMeetup(_ meetup: Meetup) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newMeetup = meetup
        newMeetup.id = id
        newMeetup.authorId = uid
        try await db.collection(Collections.meetups).document(id).setData(encode(newMeetup))
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newMeetup.title,
            program: newMeetup.programTag,
            category: "Meetup"
        )
        return id
    }

    func fetchMeetups() async throws -> [Meetup] {
        try await syncFirestoreAuthSession()
        let query = try await db.collection(Collections.meetups).order(by: "date", descending: false).getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: Meetup.self, fallbackId: $0.documentID) }
    }

    func fetchMeetupsByAuthor(_ authorId: String) async throws -> [Meetup] {
        try await syncFirestoreAuthSession()
        let query = try await db.collection(Collections.meetups)
            .whereField("authorId", isEqualTo: authorId)
            .order(by: "date", descending: false)
            .getDocuments()
        return try query.documents.map { try decode(data: $0.data(), as: Meetup.self, fallbackId: $0.documentID) }
    }

    // MARK: - Events

    func fetchEvents(campus: Campus?) async throws -> [Event] {
        try await syncFirestoreAuthSession()
        var query: Query = db.collection(Collections.events)
        if let campus {
            query = query.whereField("campus", isEqualTo: campus.rawValue)
        }
        let snaps = try await query.order(by: "date", descending: false).getDocuments()
        return try snaps.documents.map { try decode(data: $0.data(), as: Event.self, fallbackId: $0.documentID) }
    }

    // MARK: - Connect chat

    func fetchChatThreads(for userId: String) async throws -> [ChatThread] {
        try await syncFirestoreAuthSession()
        let snaps = try await db.collection(Collections.chatThreads)
            .whereField("participantIds", arrayContains: userId)
            .order(by: "lastMessageAt", descending: true)
            .getDocuments()
        return try snaps.documents.map { try decode(data: $0.data(), as: ChatThread.self, fallbackId: $0.documentID) }
    }

    func fetchChatMessages(threadId: String) async throws -> [ChatMessage] {
        try await syncFirestoreAuthSession()
        let snaps = try await db.collection(Collections.chatThreads)
            .document(threadId)
            .collection("messages")
            .order(by: "sentAt", descending: false)
            .getDocuments()
        return try snaps.documents.map { try decode(data: $0.data(), as: ChatMessage.self, fallbackId: $0.documentID) }
    }

    /// Live updates whenever the inbox query result changes for this user.
    func observeChatThreads(for userId: String, onUpdate: @escaping ([ChatThread]) -> Void) -> ListenerRegistration {
        db.collection(Collections.chatThreads)
            .whereField("participantIds", arrayContains: userId)
            .order(by: "lastMessageAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    FirestoreLog.firestore.error("chatThreads listen failed: \(error.localizedDescription)")
                    onUpdate([])
                    return
                }
                guard let self, let snapshot else {
                    onUpdate([])
                    return
                }
                let threads = snapshot.documents.compactMap { doc -> ChatThread? in
                    try? self.decode(data: doc.data(), as: ChatThread.self, fallbackId: doc.documentID)
                }
                onUpdate(threads)
            }
    }

    /// Live updates for a single thread’s transcript.
    func observeChatMessages(threadId: String, onUpdate: @escaping ([ChatMessage]) -> Void) -> ListenerRegistration {
        db.collection(Collections.chatThreads).document(threadId).collection("messages")
            .order(by: "sentAt", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    FirestoreLog.firestore.error("messages/\(threadId) listen failed: \(error.localizedDescription)")
                    onUpdate([])
                    return
                }
                guard let self, let snapshot else {
                    onUpdate([])
                    return
                }
                let messages = snapshot.documents.compactMap { doc -> ChatMessage? in
                    try? self.decode(data: doc.data(), as: ChatMessage.self, fallbackId: doc.documentID)
                }
                onUpdate(messages)
            }
    }

    private func chatPreviewLine(_ text: String) -> String {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.count <= 140 { return t }
        return String(t.prefix(140)) + "…"
    }

    func sendChatMessage(threadId: String, text: String) async throws -> ChatMessage {
        try await syncFirestoreAuthSession()
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        guard let user = try await fetchUser(uid: uid) else { throw AppError.notAuthenticated }
        let message = ChatMessage(
            id: UUID().uuidString,
            threadId: threadId,
            senderId: uid,
            senderName: user.name,
            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
            sentAt: Date()
        )
        let messageRef = db.collection(Collections.chatThreads).document(threadId).collection("messages").document(message.id)
        try await messageRef.setData(encode(message))

        let threadRef = db.collection(Collections.chatThreads).document(threadId)
        let threadSnap = try await threadRef.getDocument()
        guard let data = threadSnap.data() else {
            throw AppError.firestore("Thread not found.")
        }
        var thread = try decode(data: data, as: ChatThread.self, fallbackId: threadId)
        thread.lastMessageAt = message.sentAt
        thread.lastMessagePreview = chatPreviewLine(message.text)
        for participant in thread.participantIds where participant != message.senderId {
            let existing = thread.unreadCountByUserId[participant] ?? 0
            thread.unreadCountByUserId[participant] = existing + 1
        }
        try await threadRef.setData(encode(thread), merge: true)
        return message
    }

    func simulateIncomingMessage(threadId: String, text: String, senderName: String = "Campus Coach") async throws -> ChatMessage {
        guard let currentUserId else { throw AppError.notAuthenticated }
        let senderId = "demo-incoming-\(threadId)"
        let message = ChatMessage(
            id: UUID().uuidString,
            threadId: threadId,
            senderId: senderId,
            senderName: senderName,
            text: text,
            sentAt: Date()
        )
        let messageRef = db.collection(Collections.chatThreads).document(threadId).collection("messages").document(message.id)
        try await messageRef.setData(encode(message))

        let threadRef = db.collection(Collections.chatThreads).document(threadId)
        let threadSnap = try await threadRef.getDocument()
        guard let data = threadSnap.data() else { throw AppError.firestore("Thread not found.") }
        var thread = try decode(data: data, as: ChatThread.self, fallbackId: threadId)
        thread.lastMessageAt = message.sentAt
        thread.lastMessagePreview = chatPreviewLine(message.text)
        for participant in thread.participantIds where participant != message.senderId {
            let existing = thread.unreadCountByUserId[participant] ?? 0
            thread.unreadCountByUserId[participant] = existing + 1
        }
        try await threadRef.setData(encode(thread), merge: true)

        let prefs = await fetchNotificationPreferences(for: currentUserId)
        if prefs.notifyForMessages {
            await LocalNotificationManager.shared.notify(
                title: senderName,
                body: text,
                idPrefix: "incoming-chat"
            )
        }
        return message
    }

    func markThreadRead(threadId: String, userId: String) async {
        let ref = db.collection(Collections.chatThreads).document(threadId)
        guard let data = try? await ref.getDocument().data() else { return }
        guard var thread = try? decode(data: data, as: ChatThread.self, fallbackId: threadId) else { return }
        thread.unreadCountByUserId[userId] = 0
        try? await ref.setData(encode(thread), merge: true)
    }

    func ensureMyProgramRoom(for userId: String, program: Program) async throws -> ChatThread {
        let roomId = "program-room-\(program.id)"
        let usersInProgram = try await db.collection(Collections.users)
            .whereField("program", isEqualTo: program.rawValue)
            .getDocuments()
        let memberIds = Set(usersInProgram.documents.map(\.documentID))
        let ref = db.collection(Collections.chatThreads).document(roomId)
        if let data = try await ref.getDocument().data() {
            var existing = try decode(data: data, as: ChatThread.self, fallbackId: roomId)
            let merged = Set(existing.participantIds).union(memberIds).union([userId])
            existing.participantIds = Array(merged)
            try await ref.setData(encode(existing), merge: true)
            return existing
        }
        let participants = Array(memberIds.union([userId]))
        let thread = ChatThread(
            id: roomId,
            title: "\(program.rawValue) chat",
            kind: .program,
            participantIds: participants,
            programTag: program,
            lastMessageAt: Date(),
            unreadCountByUserId: Dictionary(uniqueKeysWithValues: participants.map { ($0, 0) }),
            lastMessagePreview: nil,
            pinnedPost: nil
        )
        try await ref.setData(encode(thread))
        return thread
    }

    func fetchUsersInProgram(_ program: Program) async throws -> [AppUser] {
        try await syncFirestoreAuthSession()
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let snaps = try await db.collection(Collections.users)
            .whereField("program", isEqualTo: program.rawValue)
            .getDocuments()
        return try snaps.documents
            .map { try decode(data: $0.data(), as: AppUser.self, fallbackId: $0.documentID) }
            .filter { $0.id != uid }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    /// Counts user profiles per program (single collection read; grouped client-side).
    func userCountsByProgram() async throws -> [Program: Int] {
        try await syncFirestoreAuthSession()
        guard currentUserId != nil else { throw AppError.notAuthenticated }
        let snaps = try await db.collection(Collections.users).getDocuments()
        var counts: [Program: Int] = [:]
        for doc in snaps.documents {
            let data = doc.data()
            guard let raw = data["program"] as? String,
                  let program = Program(rawValue: raw) else { continue }
            counts[program, default: 0] += 1
        }
        return counts
    }

    func ensureDirectThread(otherUserId: String, post: ChatPostContext?) async throws -> ChatThread {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        guard let other = try await fetchUser(uid: otherUserId) else { throw AppError.chatPeerUnavailable }
        let sortedPair = [uid, otherUserId].sorted().joined(separator: "-")
        let threadId: String
        if let post {
            threadId = "dm-\(sortedPair)-post-\(post.postId)"
        } else {
            threadId = "dm-\(sortedPair)"
        }
        let ref = db.collection(Collections.chatThreads).document(threadId)
        if let data = try await ref.getDocument().data() {
            return try decode(data: data, as: ChatThread.self, fallbackId: threadId)
        }
        let thread = ChatThread(
            id: threadId,
            title: other.name,
            kind: .direct,
            participantIds: [uid, otherUserId],
            programTag: nil,
            lastMessageAt: Date(),
            unreadCountByUserId: [uid: 0, otherUserId: 0],
            lastMessagePreview: nil,
            pinnedPost: post
        )
        try await ref.setData(encode(thread))
        return thread
    }

    // MARK: - Notification preferences

    func fetchNotificationPreferences(for userId: String) async -> NotificationPreferences {
        do {
            let ref = db.collection(Collections.notificationPreferences).document(userId)
            let snap = try await ref.getDocument()
            if let data = snap.data() {
                return try decode(data: data, as: NotificationPreferences.self, fallbackId: nil)
            }
            let program = try await fetchUser(uid: userId)?.program
            let fallback = NotificationPreferences.default(for: program)
            try await ref.setData(encode(fallback))
            return fallback
        } catch {
            return .default(for: nil)
        }
    }

    func saveNotificationPreferences(_ preferences: NotificationPreferences, for userId: String) async {
        try? await db.collection(Collections.notificationPreferences)
            .document(userId)
            .setData(encode(preferences), merge: true)
    }

    func simulateFollowedProgramPostAlert(for userId: String) async {
        let prefs = await fetchNotificationPreferences(for: userId)
        guard prefs.notifyForFollowedProgramPosts else { return }
        guard let program = prefs.followedPrograms.first else { return }
        await LocalNotificationManager.shared.notify(
            title: "New Shared opening",
            body: "\(program.rawValue): Local business needs student help this week.",
            idPrefix: "new-post-simulated"
        )
    }

    // MARK: - Demo reset

    func resetDemoData() {
        // In Firebase mode this no longer wipes shared backend state.
        // Keep as a safe local action: sign out current user.
        try? auth.signOut()
    }

    /// Seeds starter Firestore content so the app has enough data to browse.
    /// Safe to call repeatedly; it only inserts docs when collections are sparse.
    func seedSampleContentIfNeeded(for signedInUser: AppUser) async {
        do {
            async let jobsCount = db.collection(Collections.jobs).count.getAggregation(source: .server)
            async let eventsCount = db.collection(Collections.events).count.getAggregation(source: .server)
            async let usersCount = db.collection(Collections.users).count.getAggregation(source: .server)

            let existingJobs = try await jobsCount.count.intValue
            let existingEvents = try await eventsCount.count.intValue
            let existingUsers = try await usersCount.count.intValue

            if existingJobs >= 8, existingEvents >= 8, existingUsers >= 8 {
                return
            }

            await seedSampleUsersIfPossible()
            try await seedSamplePostsAndEvents(author: signedInUser)
            try await seedSampleThreadsIfPossible(for: signedInUser)
        } catch {
            // Non-fatal: app should continue even if seeding is blocked by rules.
        }
    }

    // MARK: - Embedded images (Firestore document field)

    /// Base64 JPEG suitable for embedding in a Firestore document (max ~700 KB base64 string).
    func prepareEmbeddedImageString(_ image: UIImage) throws -> String {
        let resized = image.scaledToFitLongestSide(1024)
        for quality in [0.6, 0.45, 0.3, 0.2] {
            guard let data = resized.jpegData(compressionQuality: CGFloat(quality)) else { continue }
            let b64 = data.base64EncodedString()
            if b64.utf8.count <= 700_000 { return b64 }
        }
        throw AppError.imageEncodingFailed
    }

    // MARK: - Private helpers

    private func notifyForNewPostIfNeeded(authorId: String, title: String, program: Program, category: String) async {
        guard let currentUserId else { return }
        guard currentUserId != authorId else { return }
        let prefs = await fetchNotificationPreferences(for: currentUserId)
        guard prefs.notifyForFollowedProgramPosts else { return }
        guard prefs.followedPrograms.contains(program) else { return }

        await LocalNotificationManager.shared.notify(
            title: "New \(category)",
            body: title,
            idPrefix: "new-post"
        )
    }

    private func seedSampleUsersIfPossible() async {
        let samples: [AppUser] = [
            AppUser(id: "sample-user-1", name: "Alex Chen", email: "alex.chen@mtech.edu", program: .iosAppDevelopment, skills: ["SwiftUI", "UIKit"], bio: "Building side projects and looking for teammates.", profileImageURL: nil),
            AppUser(id: "sample-user-2", name: "Jamie Ortiz", email: "jamie.ortiz@mtech.edu", program: .digitalDesign, skills: ["Figma", "Brand"], bio: "Digital design student sharing critiques weekly.", profileImageURL: nil),
            AppUser(id: "sample-user-3", name: "Paul Ruiz", email: "paul.ruiz@mtech.edu", program: .weldingTechnology, skills: ["TIG", "Layout"], bio: "Welding student always down to collaborate.", profileImageURL: nil),
            AppUser(id: "sample-user-4", name: "Sam Nguyen", email: "sam.nguyen@mtech.edu", program: .practicalNursing, skills: ["Clinical", "Study groups"], bio: "Practical nursing cohort organizer.", profileImageURL: nil),
            AppUser(id: "sample-user-5", name: "Riley Adams", email: "riley.adams@mtech.edu", program: .webProgrammingAndDevelopment, skills: ["React", "Node"], bio: "Web dev student focused on portfolio work.", profileImageURL: nil),
            AppUser(id: "sample-user-6", name: "Maya Patel", email: "maya.patel@mtech.edu", program: .networkingAndCybersecurity, skills: ["Networks", "Security"], bio: "Cyber student interested in cross-program projects.", profileImageURL: nil),
            AppUser(id: "sample-user-7", name: "Noah Kim", email: "noah.kim@mtech.edu", program: .dataTechnology, skills: ["SQL", "Dashboards"], bio: "Data tech student sharing analytics opportunities.", profileImageURL: nil)
        ]
        for user in samples {
            _ = try? await createDocIfMissing(
                collection: Collections.users,
                id: user.id,
                payload: user
            )
        }
    }

    private func seedSamplePostsAndEvents(author: AppUser) async throws {
        let now = Date()
        let jobs: [JobListing] = [
            JobListing(id: "sample-job-1", authorId: author.id, title: "Part-time Mobile QA Support", role: "QA Assistant", company: "Utah Startup Lab", location: "Lehi", programTag: .softwareQualityAssurance, description: "Found this role while searching internships. Sharing for QA students who want app testing experience.", contactEmail: author.email, deadline: now.addingTimeInterval(86400 * 10), postedAt: now.addingTimeInterval(-3600)),
            JobListing(id: "sample-job-2", authorId: author.id, title: "Freelance Menu Redesign", role: "Designer", company: "Bluebird Cafe", location: "Provo", programTag: .digitalDesign, description: "Client needs a quick menu refresh. I can’t take it this month, posting for design students.", contactEmail: author.email, deadline: nil, postedAt: now.addingTimeInterval(-7200)),
            JobListing(id: "sample-job-3", authorId: author.id, title: "Front Desk Weekend Shift", role: "Student Assistant", company: "Neighborhood Clinic", location: "Orem", programTag: .medicalAssistant, description: "Clinic asked if students know anyone for weekend front desk. Might fit healthcare programs.", contactEmail: author.email, deadline: now.addingTimeInterval(86400 * 6), postedAt: now.addingTimeInterval(-10800)),
            JobListing(id: "sample-job-4", authorId: author.id, title: "Junior Web Support", role: "Web Assistant", company: "Local Agency", location: "Lehi", programTag: .webProgrammingAndDevelopment, description: "Entry-level bug-fix and CMS support role forwarded from a mentor.", contactEmail: author.email, deadline: now.addingTimeInterval(86400 * 8), postedAt: now.addingTimeInterval(-14400)),
            JobListing(id: "sample-job-5", authorId: author.id, title: "Help Desk Evening Role", role: "IT Support", company: "City Office", location: "Payson", programTag: .networkingAndCybersecurity, description: "Evening help desk opportunity. Sharing for networking/cyber students.", contactEmail: author.email, deadline: nil, postedAt: now.addingTimeInterval(-18000)),
            JobListing(id: "sample-job-6", authorId: author.id, title: "Shop Fabrication Assistant", role: "Fabrication Assistant", company: "SteelWorks", location: "Spanish Fork", programTag: .weldingTechnology, description: "Great hands-on fabrication role. Not my program, posting for anyone interested.", contactEmail: author.email, deadline: now.addingTimeInterval(86400 * 12), postedAt: now.addingTimeInterval(-21600))
        ]

        let projects: [CompletedProject] = [
            CompletedProject(id: "sample-project-1", authorId: author.id, title: "MTECH Study Planner App", description: "SwiftUI planner with reminders and shared study rooms.", toolsUsed: ["SwiftUI", "Firebase"], imageURL: nil, imageData: nil, projectURL: nil, programTag: .iosAppDevelopment, postedAt: now.addingTimeInterval(-86400 * 2)),
            CompletedProject(id: "sample-project-2", authorId: author.id, title: "Cafe Brand Kit", description: "Brand system and social templates for a local cafe.", toolsUsed: ["Figma", "Illustrator"], imageURL: nil, imageData: nil, projectURL: nil, programTag: .digitalDesign, postedAt: now.addingTimeInterval(-86400 * 3)),
            CompletedProject(id: "sample-project-3", authorId: author.id, title: "Campus Cyber Audit Script", description: "Automated script for basic endpoint checks in lab settings.", toolsUsed: ["Python", "Nmap"], imageURL: nil, imageData: nil, projectURL: nil, programTag: .networkingAndCybersecurity, postedAt: now.addingTimeInterval(-86400 * 5)),
            CompletedProject(id: "sample-project-4", authorId: author.id, title: "Welding Fixture Prototype", description: "Fixture prototype with cost/time comparison report.", toolsUsed: ["TIG", "CAD"], imageURL: nil, imageData: nil, projectURL: nil, programTag: .weldingTechnology, postedAt: now.addingTimeInterval(-86400 * 4))
        ]

        let teammateRequests: [TeammateRequest] = [
            TeammateRequest(id: "sample-team-1", authorId: author.id, title: "Need UI Designer for Student App", description: "Building an app MVP and need help on UI polish and visual language.", neededSkills: ["Figma", "Design systems"], programTag: .digitalDesign, deadline: now.addingTimeInterval(86400 * 14), contactEmail: author.email, isOpen: true, postedAt: now.addingTimeInterval(-5400)),
            TeammateRequest(id: "sample-team-2", authorId: author.id, title: "Looking for QA Teammate", description: "Need someone to build test plans and run smoke tests weekly.", neededSkills: ["QA", "Test cases"], programTag: .softwareQualityAssurance, deadline: now.addingTimeInterval(86400 * 9), contactEmail: author.email, isOpen: true, postedAt: now.addingTimeInterval(-6800)),
            TeammateRequest(id: "sample-team-3", authorId: author.id, title: "Need Backend Partner", description: "Building a web app prototype and need API/database help.", neededSkills: ["Node", "Firestore"], programTag: .webProgrammingAndDevelopment, deadline: now.addingTimeInterval(86400 * 20), contactEmail: author.email, isOpen: true, postedAt: now.addingTimeInterval(-8200))
        ]

        let meetups: [Meetup] = [
            Meetup(id: "sample-meetup-1", authorId: author.id, title: "Portfolio Review Night", description: "Bring your portfolio and get feedback from peers across programs.", location: "Lehi Campus Commons", date: now.addingTimeInterval(86400 * 2), programTag: .digitalDesign, contactEmail: author.email, postedAt: now.addingTimeInterval(-7600)),
            Meetup(id: "sample-meetup-2", authorId: author.id, title: "Study Group: Anatomy + Flashcards", description: "Open study session for healthcare pathways and anyone interested.", location: "Orem Study Lab 3", date: now.addingTimeInterval(86400 * 3), programTag: .practicalNursing, contactEmail: author.email, postedAt: now.addingTimeInterval(-8600)),
            Meetup(id: "sample-meetup-3", authorId: author.id, title: "Code + Coffee Hangout", description: "Casual meetup for coding students and collaborators from other programs.", location: "Provo Student Lounge", date: now.addingTimeInterval(86400 * 5), programTag: .iosAppDevelopment, contactEmail: author.email, postedAt: now.addingTimeInterval(-9400))
        ]

        let events: [Event] = [
            Event(
                id: "sample-event-1",
                title: "Career Fair: Local Employers",
                date: now.addingTimeInterval(86400 * 1),
                campus: .orem,
                description: "Meet employers from healthcare, tech, and trades. Bring resumes and dress for introductions.",
                audience: "All students",
                venue: "Gymnasium – Main floor"
            ),
            Event(
                id: "sample-event-2",
                title: "Cross-Program Networking Mixer",
                date: now.addingTimeInterval(86400 * 2),
                campus: .lehi,
                description: "Casual networking with snacks. Meet peers from other programs and swap project ideas.",
                audience: "All students; every program welcome",
                venue: "Student Commons"
            ),
            Event(
                id: "sample-event-3",
                title: "Resume & Interview Workshop",
                date: now.addingTimeInterval(86400 * 4),
                campus: .provo,
                description: "Walk through resume critiques and mock interview prompts with staff and peer coaches.",
                audience: "Anyone preparing for jobs or internships",
                venue: "Career Lab – Room 112"
            ),
            Event(
                id: "sample-event-4",
                title: "Design + Dev Collaboration Night",
                date: now.addingTimeInterval(86400 * 6),
                campus: .orem,
                description: "Short talks and breakout groups pairing designers and developers for real project workflows.",
                audience: "Design and dev students; others curious about collaboration welcome",
                venue: "Innovation Studio"
            ),
            Event(
                id: "sample-event-5",
                title: "Healthcare Simulation Open Lab",
                date: now.addingTimeInterval(86400 * 7),
                campus: .spanishFork,
                description: "Tour simulation bays and optional hands-on stations with staff oversight.",
                audience: "All students; observers welcome",
                venue: "Health Sciences wing – Simulation Center"
            ),
            Event(
                id: "sample-event-6",
                title: "Trades Demo Showcase",
                date: now.addingTimeInterval(86400 * 8),
                campus: .payson,
                description: "Live demos spanning welding, machining, and automation with Q&A.",
                audience: "All programs; trades-curious students especially",
                venue: "Trades shop floor – Bay 2"
            ),
            Event(
                id: "sample-event-7",
                title: "Cybersecurity Fundamentals Session",
                date: now.addingTimeInterval(86400 * 10),
                campus: .wasatch,
                description: "Foundational threats, safe habits, and career paths — no prerequisites.",
                audience: "All students; no prior security experience needed",
                venue: "Computer Lab C"
            ),
            Event(
                id: "sample-event-8",
                title: "Student Founder Pitch Night",
                date: now.addingTimeInterval(86400 * 12),
                campus: .lehi,
                description: "Three-minute pitches, audience feedback rounds, and open networking afterward.",
                audience: "All students interested in entrepreneurship",
                venue: "Auditorium – Building B"
            )
        ]

        for item in jobs {
            _ = try await createDocIfMissing(collection: Collections.jobs, id: item.id, payload: item)
        }
        for item in projects {
            _ = try await createDocIfMissing(collection: Collections.projects, id: item.id, payload: item)
        }
        for item in teammateRequests {
            _ = try await createDocIfMissing(collection: Collections.teammateRequests, id: item.id, payload: item)
        }
        for item in meetups {
            _ = try await createDocIfMissing(collection: Collections.meetups, id: item.id, payload: item)
        }
        for item in events {
            _ = try await createDocIfMissing(collection: Collections.events, id: item.id, payload: item)
        }
    }

    private func seedSampleThreadsIfPossible(for currentUser: AppUser) async throws {
        let myRoomId = "program-room-\(currentUser.program.id)"
        let myRoomRef = db.collection(Collections.chatThreads).document(myRoomId)
        if (try await myRoomRef.getDocument()).data() == nil {
            let thread = ChatThread(
                id: myRoomId,
                title: "\(currentUser.program.rawValue) chat",
                kind: .program,
                participantIds: [currentUser.id],
                programTag: currentUser.program,
                lastMessageAt: Date(),
                unreadCountByUserId: [currentUser.id: 0],
                lastMessagePreview: nil,
                pinnedPost: nil
            )
            try await myRoomRef.setData(encode(thread))
        }
    }

    @discardableResult
    private func createDocIfMissing<T: Encodable>(collection: String, id: String, payload: T) async throws -> Bool {
        let ref = db.collection(collection).document(id)
        let snap = try await ref.getDocument()
        if snap.exists {
            return false
        }
        try await ref.setData(encode(payload))
        return true
    }

    private func encode<T: Encodable>(_ value: T) -> [String: Any] {
        do {
            let data = try encoder.encode(value)
            let raw = try JSONSerialization.jsonObject(with: data)
            return raw as? [String: Any] ?? [:]
        } catch {
            return [:]
        }
    }

    /// Firestore snapshots use native `Timestamp` values; `JSONSerialization` rejects them unless converted.
    private func normalizeFirestoreValueForJSON(_ value: Any) -> Any {
        switch value {
        case let timestamp as Timestamp:
            return timestamp.dateValue().timeIntervalSince1970 * 1000
        case let dict as [String: Any]:
            return dict.mapValues { normalizeFirestoreValueForJSON($0) }
        case let dict as NSDictionary:
            var out: [String: Any] = [:]
            dict.enumerateKeysAndObjects { key, obj, _ in
                guard let ks = key as? String else { return }
                out[ks] = normalizeFirestoreValueForJSON(obj as Any)
            }
            return out
        case let array as [Any]:
            return array.map { normalizeFirestoreValueForJSON($0) }
        case let array as NSArray:
            return array.map { normalizeFirestoreValueForJSON($0 as Any) }
        default:
            return value
        }
    }

    private func normalizeFirestoreDictionaryForJSON(_ data: [String: Any]) -> [String: Any] {
        data.mapValues { normalizeFirestoreValueForJSON($0) }
    }

    private func decode<T: Decodable>(data: [String: Any], as type: T.Type, fallbackId: String?) throws -> T {
        var payload = normalizeFirestoreDictionaryForJSON(data)
        if let fallbackId, payload["id"] == nil {
            payload["id"] = fallbackId
        }
        let jsonData = try JSONSerialization.data(withJSONObject: payload)
        return try decoder.decode(T.self, from: jsonData)
    }
}

private extension UIImage {
    func scaledToFitLongestSide(_ longest: CGFloat) -> UIImage {
        let maxDimension = max(size.width, size.height)
        let scale = min(1, longest / maxDimension)
        if scale >= 1 { return self }
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
