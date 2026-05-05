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

    private var usersById: [String: AppUser] = [:]
    private var jobsById: [String: JobListing] = [:]
    private var projectsById: [String: CompletedProject] = [:]
    private var teammatesById: [String: TeammateRequest] = [:]
    private var meetupsById: [String: Meetup] = [:]
    private var eventsById: [String: Event] = [:]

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
        _ = password
        try requireMtechEmail(email)
        let uid = UUID().uuidString
        currentAuthId = uid
        currentAuthEmailValue = email.lowercased()
        persistState()
        notifyAuthListeners()
    }

    func signIn(email: String, password: String) async throws {
        _ = password
        try requireMtechEmail(email)

        if let existing = usersById.values.first(where: { $0.email.lowercased() == email.lowercased() }) {
            currentAuthId = existing.id
            currentAuthEmailValue = existing.email.lowercased()
        } else {
            currentAuthId = UUID().uuidString
            currentAuthEmailValue = email.lowercased()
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

    // MARK: - Demo reset

    func resetDemoData() {
        defaults.removeObject(forKey: Self.persistedStateKey)
        defaults.removeObject(forKey: "mtechhub.demo.persistedState")
        currentAuthId = nil
        currentAuthEmailValue = nil
        usersById = [:]
        jobsById = [:]
        projectsById = [:]
        teammatesById = [:]
        meetupsById = [:]
        eventsById = [:]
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

    private func seedDemoEvents() {
        let samples: [Event] = [
            Event(id: UUID().uuidString, title: "iOS Sprint Night", date: Date().addingTimeInterval(60 * 60 * 24), campus: .orem, description: "Pair programming and portfolio feedback."),
            Event(id: UUID().uuidString, title: "Design Critique", date: Date().addingTimeInterval(60 * 60 * 48), campus: .provo, description: "Digital Design showcase and peer reviews."),
            Event(id: UUID().uuidString, title: "Welding Lab Meet", date: Date().addingTimeInterval(60 * 60 * 72), campus: .lehi, description: "Hands-on collaboration and safety refresh."),
            Event(id: UUID().uuidString, title: "Nursing Skills Exchange", date: Date().addingTimeInterval(60 * 60 * 96), campus: .spanishFork, description: "Cross-program patient-simulation workshop.")
        ]
        eventsById = Dictionary(uniqueKeysWithValues: samples.map { ($0.id, $0) })
    }

    private func seedDemoData() {
        let demoUser = AppUser(
            id: UUID().uuidString,
            name: "Demo Student",
            email: "demo@mtech.edu",
            program: .iosDevelopment,
            skills: ["SwiftUI", "Figma"],
            bio: "Building the MTech Connect Hub demo app.",
            profileImageURL: nil
        )
        usersById[demoUser.id] = demoUser

        let job1 = JobListing(
            id: UUID().uuidString,
            authorId: demoUser.id,
            title: "Student Lab Assistant",
            role: "Lab Assistant",
            company: "MTech Labs",
            location: "Orem",
            programTag: .welding,
            description: "Help peers during open lab hours. 10 hrs/week.",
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
            description: "Logo + menu refresh. Portfolio piece friendly.",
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
            programTag: .iosDevelopment,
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
            programTag: .welding,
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
            programTag: .nursing,
            contactEmail: "demo@mtech.edu",
            postedAt: Date().addingTimeInterval(-5000)
        )
        meetupsById[meet1.id] = meet1
    }

    private func persistState() {
        let state = PersistedState(
            currentAuthId: currentAuthId,
            currentAuthEmailValue: currentAuthEmailValue,
            users: Array(usersById.values),
            jobs: Array(jobsById.values),
            projects: Array(projectsById.values),
            teammates: Array(teammatesById.values),
            meetups: Array(meetupsById.values),
            events: Array(eventsById.values)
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
            usersById = Dictionary(uniqueKeysWithValues: state.users.map { ($0.id, $0) })
            jobsById = Dictionary(uniqueKeysWithValues: state.jobs.map { ($0.id, $0) })
            projectsById = Dictionary(uniqueKeysWithValues: state.projects.map { ($0.id, $0) })
            teammatesById = Dictionary(uniqueKeysWithValues: state.teammates.map { ($0.id, $0) })
            meetupsById = Dictionary(uniqueKeysWithValues: state.meetups.map { ($0.id, $0) })
            eventsById = Dictionary(uniqueKeysWithValues: state.events.map { ($0.id, $0) })
            return true
        } catch {
            return false
        }
    }

    private static let persistedStateKey = "mtechhub.demo.persistedState.v2"
}

private struct PersistedState: Codable {
    let currentAuthId: String?
    let currentAuthEmailValue: String?
    let users: [AppUser]
    let jobs: [JobListing]
    let projects: [CompletedProject]
    let teammates: [TeammateRequest]
    let meetups: [Meetup]
    let events: [Event]
}
