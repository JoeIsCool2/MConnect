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
    var isLoading = false
    var errorMessage: String?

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
