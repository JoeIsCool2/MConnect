//
//  AuthViewModel.swift
//  MConnect
//

import Foundation
import Observation

enum AuthState: Equatable {
    case signedOut
    case needsProfile
    case signedIn(AppUser)
}

@MainActor
@Observable
final class AuthViewModel {
    private let firebase = FirebaseManager.shared

    var authState: AuthState = .signedOut
    var isLoading = false
    var errorMessage: String?

    init() {
        _ = firebase.addAuthStateListener { [weak self] uid in
            guard let self else { return }
            Task { @MainActor in
                await self.handleAuthChange(uid: uid)
            }
        }
        Task { @MainActor in
            await handleAuthChange(uid: firebase.currentUserId)
        }
    }

    private func handleAuthChange(uid: String?) async {
        errorMessage = nil
        guard let uid else {
            authState = .signedOut
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let user = try await firebase.fetchUser(uid: uid)
            if let user, !user.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                await firebase.seedSampleContentIfNeeded(for: user)
                authState = .signedIn(user)
            } else {
                authState = .needsProfile
            }
        } catch {
            mapError(error)
            authState = .needsProfile
        }
    }

    func signUp(email: String, password: String) async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await firebase.signUp(email: email, password: password)
        } catch {
            mapError(error)
        }
    }

    func signIn(email: String, password: String) async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await firebase.signIn(email: email, password: password)
        } catch {
            mapError(error)
        }
    }

    func signOut() {
        errorMessage = nil
        do {
            try firebase.signOut()
        } catch {
            mapError(error)
        }
    }

    func completeProfile(name: String, program: Program, skills: [String], bio: String) async {
        guard let uid = firebase.currentUserId else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        guard let email = firebase.currentUserEmail else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        let user = AppUser(
            id: uid,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email,
            program: program,
            skills: skills,
            bio: bio.trimmingCharacters(in: .whitespacesAndNewlines),
            profileImageURL: nil
        )
        do {
            try await firebase.saveUser(user, uid: uid)
            await firebase.seedSampleContentIfNeeded(for: user)
            authState = .signedIn(user)
        } catch {
            mapError(error)
        }
    }

    func updateProfile(name: String, program: Program, skills: [String], bio: String) async {
        guard let uid = firebase.currentUserId else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        guard let email = firebase.currentUserEmail else {
            errorMessage = AppError.notAuthenticated.localizedDescription
            return
        }
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        let existing = try? await firebase.fetchUser(uid: uid)
        let user = AppUser(
            id: uid,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email,
            program: program,
            skills: skills,
            bio: bio.trimmingCharacters(in: .whitespacesAndNewlines),
            profileImageURL: existing?.profileImageURL
        )
        do {
            try await firebase.saveUser(user, uid: uid)
            await firebase.seedSampleContentIfNeeded(for: user)
            authState = .signedIn(user)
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
