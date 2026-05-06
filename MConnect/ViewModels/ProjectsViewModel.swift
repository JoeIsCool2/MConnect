//
//  ProjectsViewModel.swift
//  MConnect
//

import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class ProjectsViewModel {
    private let firebase = FirebaseManager.shared

    var projects: [CompletedProject] = []
    var searchText = ""
    var isLoading = false
    var errorMessage: String?

    var filteredProjects: [CompletedProject] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = projects
        guard !q.isEmpty else { return base }
        return base.filter { project in
            let tools = project.toolsUsed.joined(separator: " ")
            return [
                project.title,
                project.description,
                tools,
                project.programTag.rawValue
            ]
                .joined(separator: " ")
                .lowercased()
                .contains(q)
        }
    }

    func loadProjects() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            projects = try await firebase.fetchProjects()
        } catch {
            mapError(error)
        }
    }

    func createProject(
        title: String,
        description: String,
        toolsUsed: [String],
        programTag: Program,
        projectURL: String?,
        image: UIImage?
    ) async {
        errorMessage = nil
        guard let uid = firebase.currentUserId else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        var imageURL: String?
        if let image {
            guard let data = image.jpegData(compressionQuality: 0.85) else {
                errorMessage = AppError.imageEncodingFailed.localizedDescription
                return
            }
            do {
                let url = try await firebase.uploadImageData(data, userId: uid)
                imageURL = url.absoluteString
            } catch {
                mapError(error)
                return
            }
        }
        let trimmedURL = projectURL?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        let project = CompletedProject(
            id: "",
            authorId: "",
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            toolsUsed: toolsUsed,
            imageURL: imageURL,
            projectURL: trimmedURL,
            programTag: programTag,
            postedAt: Date()
        )
        do {
            _ = try await firebase.createProject(project)
            await loadProjects()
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

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
