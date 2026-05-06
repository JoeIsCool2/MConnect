//
//  MeetupsViewModel.swift
//  MConnect
//

import Foundation
import Observation

@MainActor
@Observable
final class MeetupsViewModel {
    private let firebase = FirebaseManager.shared

    var meetups: [Meetup] = []
    var searchText = ""
    var isLoading = false
    var errorMessage: String?

    var filteredMeetups: [Meetup] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = meetups
        guard !q.isEmpty else { return base }
        return base.filter { m in
            [
                m.title,
                m.description,
                m.location,
                m.programTag.rawValue
            ]
                .joined(separator: " ")
                .lowercased()
                .contains(q)
        }
    }

    func loadMeetups() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            meetups = try await firebase.fetchMeetups()
        } catch {
            mapError(error)
        }
    }

    func createMeetup(
        title: String,
        description: String,
        location: String,
        date: Date,
        programTag: Program,
        contactEmail: String
    ) async {
        errorMessage = nil
        guard firebase.currentUserId != nil else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        let meetup = Meetup(
            id: "",
            authorId: "",
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            date: date,
            programTag: programTag,
            contactEmail: contactEmail.trimmingCharacters(in: .whitespacesAndNewlines),
            postedAt: Date()
        )
        do {
            _ = try await firebase.createMeetup(meetup)
            await loadMeetups()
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
