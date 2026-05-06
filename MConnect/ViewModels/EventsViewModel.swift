//
//  EventsViewModel.swift
//  MConnect
//

import Foundation
import Observation

@MainActor
@Observable
final class EventsViewModel {
    private let firebase = FirebaseManager.shared

    var events: [Event] = []
    var selectedCampus: Campus?
    /// Client-side filter for titles, descriptions, and campus names.
    var searchText = ""
    var isLoading = false
    var errorMessage: String?

    var displayedEvents: [Event] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = events
        guard !q.isEmpty else { return base }
        return base.filter { event in
            [event.title, event.description, event.campus.rawValue]
                .joined(separator: " ")
                .lowercased()
                .contains(q)
        }
    }

    func loadEvents() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            events = try await firebase.fetchEvents(campus: selectedCampus)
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
