//
//  ProfileSetupView.swift
//  MConnect
//

import SwiftUI

struct ProfileSetupView: View {
    @Bindable var authViewModel: AuthViewModel
    @State private var name = ""
    @State private var program: Program = .iosDevelopment
    @State private var skillsText = ""
    @State private var bio = ""

    var body: some View {
        Form {
            ProfileFormFields(name: $name, program: $program, skillsText: $skillsText, bio: $bio)
            Section {
                Button("Save profile") {
                    let skills = skillsText
                        .split(separator: ",")
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                    Task {
                        await authViewModel.completeProfile(
                            name: name,
                            program: program,
                            skills: skills,
                            bio: bio
                        )
                    }
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .navigationTitle("Setup")
    }
}

#Preview {
    NavigationStack {
        ProfileSetupView(authViewModel: AuthViewModel())
    }
}
