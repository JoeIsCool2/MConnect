//
//  ProfileEditView.swift
//  MConnect
//

import SwiftUI

struct ProfileEditView: View {
    @Bindable var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var program: Program = .iosAppDevelopment
    @State private var skillsText = ""
    @State private var bio = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        Text("Profile photo")
                            .font(AppTheme.eyebrow)
                            .foregroundStyle(AppTheme.brandMaroon)
                        Text("Update your portrait")
                            .font(AppTheme.sectionTitle)
                        Text("Portrait upload arrives when design + Firebase storage are wired up.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        DesignerPlaceholderView(
                            slotDescription: "Profile photo placeholder",
                            minHeight: 140,
                            tint: AppTheme.brandMaroon
                        )
                    }
                    .padding(.vertical, AppTheme.Spacing.xs)
                    .listRowInsets(EdgeInsets(top: AppTheme.Spacing.md, leading: AppTheme.Spacing.lg, bottom: AppTheme.Spacing.md, trailing: AppTheme.Spacing.lg))
                    .listRowBackground(Color.clear)
                }

                ProfileFormFields(name: $name, program: $program, skillsText: $skillsText, bio: $bio)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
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
                    .bold()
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
