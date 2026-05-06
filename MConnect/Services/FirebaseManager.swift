//
//  FirebaseManager.swift
//  MConnect
//
//  Demo-only in-memory backend.
//

import Foundation

typealias AuthStateDidChangeListenerHandle = UUID

final class FirebaseManager {
    static let shared = FirebaseManager()

    static let mtechEmailSuffix = "@mtech.edu"

    private var currentAuthId: String?
    private var currentAuthEmailValue: String?
    private var authPasswordsByEmail: [String: String] = [:]

    private var usersById: [String: AppUser] = [:]
    private var jobsById: [String: JobListing] = [:]
    private var projectsById: [String: CompletedProject] = [:]
    private var teammatesById: [String: TeammateRequest] = [:]
    private var meetupsById: [String: Meetup] = [:]
    private var eventsById: [String: Event] = [:]
    private var chatThreadsById: [String: ChatThread] = [:]
    private var chatMessagesByThreadId: [String: [ChatMessage]] = [:]
    private var notificationPrefsByUserId: [String: NotificationPreferences] = [:]

    private var authListeners: [AuthStateDidChangeListenerHandle: (String?) -> Void] = [:]
    private let defaults = UserDefaults.standard

    private init() {
        if !loadPersistedState() {
            seedDemoEvents()
            seedDemoData()
            persistState()
        }
    }

    func isMtechEmail(_ email: String) -> Bool {
        email.lowercased().hasSuffix(Self.mtechEmailSuffix)
    }

    private func requireMtechEmail(_ email: String) throws {
        guard isMtechEmail(email) else { throw AppError.invalidEmailDomain }
    }

    // MARK: - Auth

    func signUp(email: String, password: String) async throws {
        try requireMtechEmail(email)
        let normalizedEmail = email.lowercased()
        if authPasswordsByEmail[normalizedEmail] != nil {
            throw AppError.auth("An account already exists for this email.")
        }
        let uid = UUID().uuidString
        currentAuthId = uid
        currentAuthEmailValue = normalizedEmail
        authPasswordsByEmail[normalizedEmail] = password
        persistState()
        notifyAuthListeners()
    }

    func signIn(email: String, password: String) async throws {
        try requireMtechEmail(email)
        let normalizedEmail = email.lowercased()

        if let savedPassword = authPasswordsByEmail[normalizedEmail], savedPassword != password {
            throw AppError.auth("Incorrect password.")
        }

        if let existing = usersById.values.first(where: { $0.email.lowercased() == normalizedEmail }) {
            currentAuthId = existing.id
            currentAuthEmailValue = existing.email.lowercased()
        } else {
            currentAuthId = UUID().uuidString
            currentAuthEmailValue = normalizedEmail
            authPasswordsByEmail[normalizedEmail] = password
        }
        persistState()
        notifyAuthListeners()
    }

    func signOut() throws {
        currentAuthId = nil
        currentAuthEmailValue = nil
        persistState()
        notifyAuthListeners()
    }

    var currentUserId: String? { currentAuthId }

    var currentUserEmail: String? { currentAuthEmailValue }

    func addAuthStateListener(_ handler: @escaping (String?) -> Void) -> AuthStateDidChangeListenerHandle {
        let handle = UUID()
        authListeners[handle] = handler
        handler(currentAuthId)
        return handle
    }

    func removeAuthStateListener(_ handle: AuthStateDidChangeListenerHandle) {
        authListeners.removeValue(forKey: handle)
    }

    // MARK: - Users

    func fetchUser(uid: String) async throws -> AppUser? {
        usersById[uid]
    }

    func saveUser(_ user: AppUser, uid: String) async throws {
        var toSave = user
        toSave.id = uid
        usersById[uid] = toSave
        persistState()
    }

    // MARK: - Jobs

    func createJob(_ job: JobListing) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newJob = job
        newJob.id = id
        newJob.authorId = uid
        jobsById[id] = newJob
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newJob.title,
            program: newJob.programTag,
            category: "Shared opening"
        )
        persistState()
        return id
    }

    func fetchJobs() async throws -> [JobListing] {
        jobsById.values.sorted { $0.postedAt > $1.postedAt }
    }

    func fetchJobsByAuthor(_ authorId: String) async throws -> [JobListing] {
        jobsById.values
            .filter { $0.authorId == authorId }
            .sorted { $0.postedAt > $1.postedAt }
    }

    // MARK: - Completed projects

    func createProject(_ project: CompletedProject) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newProject = project
        newProject.id = id
        newProject.authorId = uid
        projectsById[id] = newProject
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newProject.title,
            program: newProject.programTag,
            category: "Project"
        )
        persistState()
        return id
    }

    func fetchProjects() async throws -> [CompletedProject] {
        projectsById.values.sorted { $0.postedAt > $1.postedAt }
    }

    func fetchProjectsByAuthor(_ authorId: String) async throws -> [CompletedProject] {
        projectsById.values
            .filter { $0.authorId == authorId }
            .sorted { $0.postedAt > $1.postedAt }
    }

    // MARK: - Teammate requests

    func createTeammateRequest(_ request: TeammateRequest) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newRequest = request
        newRequest.id = id
        newRequest.authorId = uid
        newRequest.isOpen = true
        teammatesById[id] = newRequest
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newRequest.title,
            program: newRequest.programTag,
            category: "Teammate request"
        )
        persistState()
        return id
    }

    func fetchTeammateRequests() async throws -> [TeammateRequest] {
        teammatesById.values
            .filter(\.isOpen)
            .sorted { $0.postedAt > $1.postedAt }
    }

    func fetchTeammateRequestsByAuthor(_ authorId: String) async throws -> [TeammateRequest] {
        teammatesById.values
            .filter { $0.authorId == authorId }
            .sorted { $0.postedAt > $1.postedAt }
    }

    // MARK: - Meetups

    func createMeetup(_ meetup: Meetup) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let id = UUID().uuidString
        var newMeetup = meetup
        newMeetup.id = id
        newMeetup.authorId = uid
        meetupsById[id] = newMeetup
        await notifyForNewPostIfNeeded(
            authorId: uid,
            title: newMeetup.title,
            program: newMeetup.programTag,
            category: "Meetup"
        )
        persistState()
        return id
    }

    func fetchMeetups() async throws -> [Meetup] {
        meetupsById.values.sorted { $0.date < $1.date }
    }

    func fetchMeetupsByAuthor(_ authorId: String) async throws -> [Meetup] {
        meetupsById.values
            .filter { $0.authorId == authorId }
            .sorted { $0.date < $1.date }
    }

    // MARK: - Events

    func fetchEvents(campus: Campus?) async throws -> [Event] {
        let filtered = eventsById.values.filter { event in
            if let campus {
                return event.campus == campus
            }
            return true
        }
        return filtered.sorted(by: { $0.date < $1.date })
    }

    // MARK: - Connect chat

    func fetchChatThreads(for userId: String) async throws -> [ChatThread] {
        chatThreadsById.values
            .filter { $0.participantIds.contains(userId) }
            .sorted { $0.lastMessageAt > $1.lastMessageAt }
    }

    func fetchChatMessages(threadId: String) async throws -> [ChatMessage] {
        chatMessagesByThreadId[threadId, default: []].sorted { $0.sentAt < $1.sentAt }
    }

    func sendChatMessage(threadId: String, text: String) async throws -> ChatMessage {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        guard let user = usersById[uid] else { throw AppError.notAuthenticated }
        let message = ChatMessage(
            id: UUID().uuidString,
            threadId: threadId,
            senderId: uid,
            senderName: user.name,
            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
            sentAt: Date()
        )
        upsertMessage(message, markUnreadForOthersIn: threadId)
        persistState()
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
        upsertMessage(message, markUnreadForOthersIn: threadId)
        if notificationPrefsByUserId[currentUserId]?.notifyForMessages ?? true {
            await LocalNotificationManager.shared.notify(
                title: senderName,
                body: text,
                idPrefix: "incoming-chat"
            )
        }
        persistState()
        return message
    }

    func markThreadRead(threadId: String, userId: String) async {
        guard var thread = chatThreadsById[threadId] else { return }
        thread.unreadCountByUserId[userId] = 0
        chatThreadsById[threadId] = thread
        persistState()
    }

    func ensureMyProgramRoom(for userId: String, program: Program) async throws -> ChatThread {
        let roomId = "program-room-\(program.id)"
        let memberIds = Set(usersById.values.filter { $0.program == program }.map(\.id))
        if var existing = chatThreadsById[roomId] {
            if !existing.participantIds.contains(userId) {
                existing.participantIds.append(userId)
            }
            let merged = Set(existing.participantIds).union(memberIds)
            existing.participantIds = Array(merged)
            chatThreadsById[roomId] = existing
            persistState()
            return existing
        }
        var participants = Array(memberIds)
        if !participants.contains(userId) {
            participants.append(userId)
        }
        let thread = ChatThread(
            id: roomId,
            title: "\(program.rawValue) chat",
            kind: .program,
            participantIds: participants,
            programTag: program,
            lastMessageAt: Date(),
            unreadCountByUserId: Dictionary(uniqueKeysWithValues: participants.map { ($0, 0) }),
            pinnedPost: nil
        )
        chatThreadsById[roomId] = thread
        if chatMessagesByThreadId[roomId] == nil {
            chatMessagesByThreadId[roomId] = []
        }
        persistState()
        return thread
    }

    func fetchUsersInProgram(_ program: Program) async throws -> [AppUser] {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        return usersById.values
            .filter { $0.program == program && $0.id != uid }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func ensureDirectThread(otherUserId: String, post: ChatPostContext?) async throws -> ChatThread {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        guard let other = usersById[otherUserId] else { throw AppError.notAuthenticated }
        let sortedPair = [uid, otherUserId].sorted().joined(separator: "-")
        let threadId: String
        if let post {
            threadId = "dm-\(sortedPair)-post-\(post.postId)"
        } else {
            threadId = "dm-\(sortedPair)"
        }
        if let existing = chatThreadsById[threadId] {
            return existing
        }
        let thread = ChatThread(
            id: threadId,
            title: other.name,
            kind: .direct,
            participantIds: [uid, otherUserId],
            programTag: nil,
            lastMessageAt: Date(),
            unreadCountByUserId: [uid: 0, otherUserId: 0],
            pinnedPost: post
        )
        chatThreadsById[threadId] = thread
        chatMessagesByThreadId[threadId] = []
        persistState()
        return thread
    }

    // MARK: - Notification preferences

    func fetchNotificationPreferences(for userId: String) async -> NotificationPreferences {
        if let existing = notificationPrefsByUserId[userId] {
            return existing
        }
        let defaultProgram = usersById[userId]?.program
        let fallback = NotificationPreferences.default(for: defaultProgram)
        notificationPrefsByUserId[userId] = fallback
        persistState()
        return fallback
    }

    func saveNotificationPreferences(_ preferences: NotificationPreferences, for userId: String) async {
        notificationPrefsByUserId[userId] = preferences
        persistState()
    }

    func simulateFollowedProgramPostAlert(for userId: String) async {
        let prefs = notificationPrefsByUserId[userId] ?? .default(for: usersById[userId]?.program)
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
        defaults.removeObject(forKey: Self.persistedStateKey)
        defaults.removeObject(forKey: "mtechhub.demo.persistedState")
        currentAuthId = nil
        currentAuthEmailValue = nil
        authPasswordsByEmail = [:]
        usersById = [:]
        jobsById = [:]
        projectsById = [:]
        teammatesById = [:]
        meetupsById = [:]
        eventsById = [:]
        chatThreadsById = [:]
        chatMessagesByThreadId = [:]
        notificationPrefsByUserId = [:]
        seedDemoEvents()
        seedDemoData()
        persistState()
        notifyAuthListeners()
    }

    // MARK: - Storage (Demo)

    func uploadImageData(_ data: Data, userId: String) async throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("mtech-hub-demo-images", isDirectory: true)
            .appendingPathComponent(userId, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let fileURL = directory.appendingPathComponent(UUID().uuidString + ".jpg")
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            throw AppError.uploadFailed(error.localizedDescription)
        }
    }

    // MARK: - Private helpers

    private func notifyAuthListeners() {
        for listener in authListeners.values {
            listener(currentAuthId)
        }
    }

    private func upsertMessage(_ message: ChatMessage, markUnreadForOthersIn threadId: String) {
        var messages = chatMessagesByThreadId[threadId, default: []]
        messages.append(message)
        messages.sort { $0.sentAt < $1.sentAt }
        chatMessagesByThreadId[threadId] = messages

        guard var thread = chatThreadsById[threadId] else { return }
        thread.lastMessageAt = message.sentAt
        for participant in thread.participantIds where participant != message.senderId {
            let existing = thread.unreadCountByUserId[participant] ?? 0
            thread.unreadCountByUserId[participant] = existing + 1
        }
        chatThreadsById[threadId] = thread
    }

    private func notifyForNewPostIfNeeded(authorId: String, title: String, program: Program, category: String) async {
        guard let currentUserId else { return }
        guard currentUserId != authorId else { return }
        let prefs = notificationPrefsByUserId[currentUserId] ?? .default(for: usersById[currentUserId]?.program)
        guard prefs.notifyForFollowedProgramPosts else { return }
        guard prefs.followedPrograms.contains(program) else { return }

        await LocalNotificationManager.shared.notify(
            title: "New \(category)",
            body: title,
            idPrefix: "new-post"
        )
    }

    private func seedDemoEvents() {
        let samples: [Event] = [
            Event(id: UUID().uuidString, title: "iOS Sprint Night", date: Date().addingTimeInterval(60 * 60 * 24), campus: .orem, description: "Pair programming and portfolio feedback. Open to all MTECH students—any program welcome."),
            Event(id: UUID().uuidString, title: "Design Critique", date: Date().addingTimeInterval(60 * 60 * 48), campus: .provo, description: "Showcase and peer reviews. Campus-wide event; students from every program can attend."),
            Event(id: UUID().uuidString, title: "Welding Lab Meet", date: Date().addingTimeInterval(60 * 60 * 72), campus: .lehi, description: "Hands-on collaboration and safety refresh. All students may join; no program restriction."),
            Event(id: UUID().uuidString, title: "Nursing Skills Exchange", date: Date().addingTimeInterval(60 * 60 * 96), campus: .spanishFork, description: "Patient-simulation workshop open to the whole campus—not limited to one program.")
        ]
        eventsById = Dictionary(uniqueKeysWithValues: samples.map { ($0.id, $0) })
    }

    private func seedDemoData() {
        let demoUser = AppUser(
            id: UUID().uuidString,
            name: "Demo Student",
            email: "demo@mtech.edu",
            program: .iosAppDevelopment,
            skills: ["SwiftUI", "Figma"],
            bio: "Building the MTech Connect Hub demo app.",
            profileImageURL: nil
        )
        usersById[demoUser.id] = demoUser
        notificationPrefsByUserId[demoUser.id] = .default(for: demoUser.program)

        let peerUser = AppUser(
            id: UUID().uuidString,
            name: "Campus Coach",
            email: "coach@mtech.edu",
            program: .webProgrammingAndDevelopment,
            skills: ["Mentoring", "Career prep"],
            bio: "Helping students connect across programs.",
            profileImageURL: nil
        )
        usersById[peerUser.id] = peerUser

        let iosBuddy = AppUser(
            id: UUID().uuidString,
            name: "Alex Chen",
            email: "alex.chen@mtech.edu",
            program: .iosAppDevelopment,
            skills: ["SwiftUI", "UIKit"],
            bio: "Second-year iOS student.",
            profileImageURL: nil
        )
        usersById[iosBuddy.id] = iosBuddy

        let weldingPaul = AppUser(
            id: UUID().uuidString,
            name: "Paul Ruiz",
            email: "paul.ruiz@mtech.edu",
            program: .weldingTechnology,
            skills: ["TIG", "Layout"],
            bio: "Welding program — happy to help with fab questions.",
            profileImageURL: nil
        )
        usersById[weldingPaul.id] = weldingPaul

        let designJamie = AppUser(
            id: UUID().uuidString,
            name: "Jamie Ortiz",
            email: "jamie.ortiz@mtech.edu",
            program: .digitalDesign,
            skills: ["Figma", "Brand"],
            bio: "Digital Design — portfolio reviews welcome.",
            profileImageURL: nil
        )
        usersById[designJamie.id] = designJamie

        let nurseSam = AppUser(
            id: UUID().uuidString,
            name: "Sam Nguyen",
            email: "sam.nguyen@mtech.edu",
            program: .practicalNursing,
            skills: ["Clinical", "Study groups"],
            bio: "Practical Nursing — organizing cross-program study nights.",
            profileImageURL: nil
        )
        usersById[nurseSam.id] = nurseSam

        let job1 = JobListing(
            id: UUID().uuidString,
            authorId: demoUser.id,
            title: "Student Lab Assistant",
            role: "Lab Assistant",
            company: "MTech Labs",
            location: "Orem",
            programTag: .weldingTechnology,
            description: "I’m in iOS dev and saw this for the welding lab—it’s not my program. Passing it along: help peers during open lab hours, about 10 hrs/week.",
            contactEmail: "demo@mtech.edu",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 14),
            postedAt: Date().addingTimeInterval(-3600)
        )
        jobsById[job1.id] = job1

        let job2 = JobListing(
            id: UUID().uuidString,
            authorId: demoUser.id,
            title: "Freelance Brand Refresh",
            role: "Designer",
            company: "Local Cafe",
            location: "Provo",
            programTag: .digitalDesign,
            description: "Owner emailed our class; I’m booked so I can’t take it. Logo + menu refresh—great Digital Design portfolio piece.",
            contactEmail: "demo@mtech.edu",
            deadline: nil,
            postedAt: Date().addingTimeInterval(-7200)
        )
        jobsById[job2.id] = job2

        let proj1 = CompletedProject(
            id: UUID().uuidString,
            authorId: demoUser.id,
            title: "Portfolio Site v1",
            description: "SwiftUI portfolio with Firebase-ready architecture.",
            toolsUsed: ["SwiftUI", "MVVM"],
            imageURL: nil,
            projectURL: "https://example.com",
            programTag: .iosAppDevelopment,
            postedAt: Date().addingTimeInterval(-86400)
        )
        projectsById[proj1.id] = proj1

        let proj2 = CompletedProject(
            id: UUID().uuidString,
            authorId: demoUser.id,
            title: "Welding Capstone Piece",
            description: "Custom bracket fabrication with TIG finish.",
            toolsUsed: ["TIG", "Layout"],
            imageURL: nil,
            projectURL: nil,
            programTag: .weldingTechnology,
            postedAt: Date().addingTimeInterval(-172800)
        )
        projectsById[proj2.id] = proj2

        let team1 = TeammateRequest(
            id: UUID().uuidString,
            authorId: demoUser.id,
            title: "Need UX for Mobile App",
            description: "Building an MVP and need someone for flows + icons.",
            neededSkills: ["Figma", "UX"],
            programTag: .digitalDesign,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 21),
            contactEmail: "demo@mtech.edu",
            isOpen: true,
            postedAt: Date().addingTimeInterval(-4000)
        )
        teammatesById[team1.id] = team1

        let meet1 = Meetup(
            id: UUID().uuidString,
            authorId: demoUser.id,
            title: "Coffee + Portfolio Swap",
            description: "Casual meetup to share portfolios and meet folks across programs.",
            location: "Lehi Campus Commons",
            date: Date().addingTimeInterval(60 * 60 * 48),
            programTag: .practicalNursing,
            contactEmail: "demo@mtech.edu",
            postedAt: Date().addingTimeInterval(-5000)
        )
        meetupsById[meet1.id] = meet1

        seedDemoChats(
            currentUser: demoUser,
            peerUser: peerUser,
            iosBuddy: iosBuddy
        )
    }

    private func seedDemoChats(
        currentUser: AppUser,
        peerUser: AppUser,
        iosBuddy: AppUser
    ) {
        let now = Date()
        let pairKey = [currentUser.id, peerUser.id].sorted().joined(separator: "-")
        let directThreadId = "dm-\(pairKey)"
        let programRoomId = "program-room-\(currentUser.program.id)"
        let iosMemberIds = [currentUser.id, iosBuddy.id]

        let directThread = ChatThread(
            id: directThreadId,
            title: peerUser.name,
            kind: .direct,
            participantIds: [currentUser.id, peerUser.id],
            programTag: nil,
            lastMessageAt: now.addingTimeInterval(-2_000),
            unreadCountByUserId: [currentUser.id: 1, peerUser.id: 0],
            pinnedPost: nil
        )
        let programThread = ChatThread(
            id: programRoomId,
            title: "\(currentUser.program.rawValue) chat",
            kind: .program,
            participantIds: iosMemberIds,
            programTag: .iosAppDevelopment,
            lastMessageAt: now.addingTimeInterval(-900),
            unreadCountByUserId: Dictionary(uniqueKeysWithValues: iosMemberIds.map { ($0, 0) }),
            pinnedPost: nil
        )

        chatThreadsById[directThreadId] = directThread
        chatThreadsById[programRoomId] = programThread

        chatMessagesByThreadId[directThreadId] = [
            ChatMessage(
                id: UUID().uuidString,
                threadId: directThreadId,
                senderId: peerUser.id,
                senderName: peerUser.name,
                text: "Hey! If you want, I can review your resume tomorrow.",
                sentAt: now.addingTimeInterval(-3_000)
            ),
            ChatMessage(
                id: UUID().uuidString,
                threadId: directThreadId,
                senderId: currentUser.id,
                senderName: currentUser.name,
                text: "That would be awesome. Thank you!",
                sentAt: now.addingTimeInterval(-2_400)
            ),
            ChatMessage(
                id: UUID().uuidString,
                threadId: directThreadId,
                senderId: peerUser.id,
                senderName: peerUser.name,
                text: "Perfect. Bring one project example too.",
                sentAt: now.addingTimeInterval(-2_000)
            )
        ]

        chatMessagesByThreadId[programRoomId] = [
            ChatMessage(
                id: UUID().uuidString,
                threadId: programRoomId,
                senderId: iosBuddy.id,
                senderName: iosBuddy.name,
                text: "Anyone want to pair on the SwiftUI assignment this week?",
                sentAt: now.addingTimeInterval(-3_500)
            ),
            ChatMessage(
                id: UUID().uuidString,
                threadId: programRoomId,
                senderId: currentUser.id,
                senderName: currentUser.name,
                text: "I'm in — afternoon lab works for me.",
                sentAt: now.addingTimeInterval(-2_800)
            ),
            ChatMessage(
                id: UUID().uuidString,
                threadId: programRoomId,
                senderId: iosBuddy.id,
                senderName: iosBuddy.name,
                text: "I'll bring my laptop — see you in lab B.",
                sentAt: now.addingTimeInterval(-900)
            )
        ]
    }

    private func persistState() {
        let state = PersistedState(
            currentAuthId: currentAuthId,
            currentAuthEmailValue: currentAuthEmailValue,
            authPasswordsByEmail: authPasswordsByEmail,
            users: Array(usersById.values),
            jobs: Array(jobsById.values),
            projects: Array(projectsById.values),
            teammates: Array(teammatesById.values),
            meetups: Array(meetupsById.values),
            events: Array(eventsById.values),
            chatThreads: Array(chatThreadsById.values),
            chatMessagesByThreadId: chatMessagesByThreadId,
            notificationPrefsByUserId: notificationPrefsByUserId
        )

        do {
            let data = try JSONEncoder().encode(state)
            defaults.set(data, forKey: Self.persistedStateKey)
        } catch {
            // Demo mode persistence should not block app behavior.
        }
    }

    private func loadPersistedState() -> Bool {
        guard let data = defaults.data(forKey: Self.persistedStateKey) else {
            return false
        }
        do {
            let state = try JSONDecoder().decode(PersistedState.self, from: data)
            currentAuthId = state.currentAuthId
            currentAuthEmailValue = state.currentAuthEmailValue
            authPasswordsByEmail = state.authPasswordsByEmail
            usersById = Dictionary(uniqueKeysWithValues: state.users.map { ($0.id, $0) })
            jobsById = Dictionary(uniqueKeysWithValues: state.jobs.map { ($0.id, $0) })
            projectsById = Dictionary(uniqueKeysWithValues: state.projects.map { ($0.id, $0) })
            teammatesById = Dictionary(uniqueKeysWithValues: state.teammates.map { ($0.id, $0) })
            meetupsById = Dictionary(uniqueKeysWithValues: state.meetups.map { ($0.id, $0) })
            eventsById = Dictionary(uniqueKeysWithValues: state.events.map { ($0.id, $0) })
            chatThreadsById = Dictionary(uniqueKeysWithValues: state.chatThreads.map { ($0.id, $0) })
            chatMessagesByThreadId = state.chatMessagesByThreadId
            notificationPrefsByUserId = state.notificationPrefsByUserId
            return true
        } catch {
            return false
        }
    }

    private static let persistedStateKey = "mtechhub.demo.persistedState.v3"
}

private struct PersistedState: Codable {
    let currentAuthId: String?
    let currentAuthEmailValue: String?
    let authPasswordsByEmail: [String: String]
    let users: [AppUser]
    let jobs: [JobListing]
    let projects: [CompletedProject]
    let teammates: [TeammateRequest]
    let meetups: [Meetup]
    let events: [Event]
    let chatThreads: [ChatThread]
    let chatMessagesByThreadId: [String: [ChatMessage]]
    let notificationPrefsByUserId: [String: NotificationPreferences]
}
