//
//  ProfileSetupView.swift
//  MConnect
//

import SwiftUI
import UIKit

struct ProfileSetupView: View {
    @Bindable var authViewModel: AuthViewModel
    @State private var name = ""
    @State private var program: Program = .iosAppDevelopment
    @State private var skillsText = ""
    @State private var bio = ""

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    Text("WELCOME")
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(AppTheme.brandMaroon)
                    Text("Let’s personalize your hub")
                        .font(AppTheme.sectionTitle)
                    Text("Tell other students what you study and how you collaborate.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Group {
                        if let art = UIImage(named: "onboarding_illustration") {
                            Image(uiImage: art)
                                .resizable()
                                .scaledToFill()
                        } else {
                            DesignerPlaceholderView(
                                slotDescription: "Onboarding illustration",
                                minHeight: 120,
                                tint: AppTheme.brandMaroon
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 120, maxHeight: 150)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                }
                .padding(.vertical, AppTheme.Spacing.xs)
                .listRowInsets(EdgeInsets(top: AppTheme.Spacing.md, leading: AppTheme.Spacing.lg, bottom: AppTheme.Spacing.md, trailing: AppTheme.Spacing.lg))
                .listRowBackground(Color.clear)
            }

            ProfileFormFields(name: $name, program: $program, skillsText: $skillsText, bio: $bio)

            Section {
                Button {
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
                } label: {
                    Text("Save profile")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(AppTheme.brandMaroon)
                .listRowInsets(EdgeInsets(top: AppTheme.Spacing.sm, leading: 0, bottom: AppTheme.Spacing.sm, trailing: 0))
                .listRowBackground(Color.clear)
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Setup")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        ProfileSetupView(authViewModel: AuthViewModel())
    }
}
