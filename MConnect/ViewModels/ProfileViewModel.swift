//
//  ProfileViewModel.swift
//  MConnect
//

import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    private let firebase = FirebaseManager.shared

    var user: AppUser?
    var myJobs: [JobListing] = []
    var myProjects: [CompletedProject] = []
    var myTeammates: [TeammateRequest] = []
    var myMeetups: [Meetup] = []
    var isLoading = false
    var errorMessage: String?

    func load() async {
        errorMessage = nil
        guard let uid = firebase.currentUserId else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            user = try await firebase.fetchUser(uid: uid)
            myJobs = try await firebase.fetchJobsByAuthor(uid)
            myProjects = try await firebase.fetchProjectsByAuthor(uid)
            myTeammates = try await firebase.fetchTeammateRequestsByAuthor(uid)
            myMeetups = try await firebase.fetchMeetupsByAuthor(uid)
        } catch {
            mapError(error)
        }
    }

    private func mapError(_ error: Error) {
        if let appError = error as? AppError {
            errorMessage = appError.localizedDescription
        } else {
            errorMessage = error.localizedDescription
        }
    }
}
