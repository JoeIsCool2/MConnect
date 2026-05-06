//
//  JobsViewModel.swift
//  MConnect
//

import Foundation
import Observation

@MainActor
@Observable
final class JobsViewModel {
    private let firebase = FirebaseManager.shared

    var jobs: [JobListing] = []
    var searchText = ""
    var isLoading = false
    var errorMessage: String?

    var filteredJobs: [JobListing] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = jobs
        guard !q.isEmpty else { return base }
        return base.filter { job in
            [
                job.title,
                job.role,
                job.company,
                job.location,
                job.description,
                job.programTag.rawValue
            ]
                .joined(separator: " ")
                .lowercased()
                .contains(q)
        }
    }

    func loadJobs() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            jobs = try await firebase.fetchJobs()
        } catch {
            mapError(error)
        }
    }

    func createJob(
        title: String,
        role: String,
        company: String,
        location: String,
        programTag: Program,
        description: String,
        contactEmail: String,
        deadline: Date?
    ) async {
        errorMessage = nil
        guard firebase.currentUserId != nil else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        let job = JobListing(
            id: "",
            authorId: "",
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            role: role.trimmingCharacters(in: .whitespacesAndNewlines),
            company: company.trimmingCharacters(in: .whitespacesAndNewlines),
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            programTag: programTag,
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            contactEmail: contactEmail.trimmingCharacters(in: .whitespacesAndNewlines),
            deadline: deadline,
            postedAt: Date()
        )
        do {
            _ = try await firebase.createJob(job)
            await loadJobs()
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
