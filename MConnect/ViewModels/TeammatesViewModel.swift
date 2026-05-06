//
//  TeammatesViewModel.swift
//  MConnect
//

import Foundation
import Observation

@MainActor
@Observable
final class TeammatesViewModel {
    private let firebase = FirebaseManager.shared

    var requests: [TeammateRequest] = []
    var searchText = ""
    var isLoading = false
    var errorMessage: String?

    var filteredRequests: [TeammateRequest] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = requests
        guard !q.isEmpty else { return base }
        return base.filter { r in
            let skills = r.neededSkills.joined(separator: " ")
            return [
                r.title,
                r.description,
                skills,
                r.programTag.rawValue
            ]
                .joined(separator: " ")
                .lowercased()
                .contains(q)
        }
    }

    func loadRequests() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            requests = try await firebase.fetchTeammateRequests()
        } catch {
            mapError(error)
        }
    }

    func createRequest(
        title: String,
        description: String,
        neededSkills: [String],
        programTag: Program,
        deadline: Date?,
        contactEmail: String
    ) async {
        errorMessage = nil
        guard firebase.currentUserId != nil else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        let request = TeammateRequest(
            id: "",
            authorId: "",
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            neededSkills: neededSkills,
            programTag: programTag,
            deadline: deadline,
            contactEmail: contactEmail.trimmingCharacters(in: .whitespacesAndNewlines),
            isOpen: true,
            postedAt: Date()
        )
        do {
            _ = try await firebase.createTeammateRequest(request)
            await loadRequests()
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
