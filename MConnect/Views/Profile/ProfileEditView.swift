//
//  ProfileEditView.swift
//  MConnect
//

import SwiftUI

struct ProfileEditView: View {
    @Bindable var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var program: Program = .iosDevelopment
    @State private var skillsText = ""
    @State private var bio = ""

    var body: some View {
        NavigationStack {
            Form {
                ProfileFormFields(name: $name, program: $program, skillsText: $skillsText, bio: $bio)
            }
            .navigationTitle("Edit profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let skills = skillsText
                            .split(separator: ",")
                            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                            .filter { !$0.isEmpty }
                        Task {
                            await authViewModel.updateProfile(
                                name: name,
                                program: program,
                                skills: skills,
                                bio: bio
                            )
                            if authViewModel.errorMessage == nil {
                                dismiss()
                            }
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                populateFromAuth()
            }
            .alert("Error", isPresented: errorBinding) {
                Button("OK", role: .cancel) { authViewModel.errorMessage = nil }
            } message: {
                Text(authViewModel.errorMessage ?? "")
            }
        }
    }

    private func populateFromAuth() {
        guard case .signedIn(let user) = authViewModel.authState else { return }
        name = user.name
        program = user.program
        skillsText = user.skills.joined(separator: ", ")
        bio = user.bio
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { authViewModel.errorMessage != nil },
            set: { if !$0 { authViewModel.errorMessage = nil } }
        )
    }
}
