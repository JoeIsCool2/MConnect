//
//  NewTeammateView.swift
//  MConnect
//

import SwiftUI

struct NewTeammateView: View {
    @Bindable var viewModel: TeammatesViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var descriptionText = ""
    @State private var skillsText = ""
    @State private var programTag: Program = .iosAppDevelopment
    @State private var contactEmail = ""
    @State private var hasDeadline = false
    @State private var deadline = Date()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ComposeHeaderStrip(
                    segment: .teammates,
                    title: "Teammate request",
                    subtitle: "Spell out roles, stacks, or meeting cadence."
                )
                Form {
                Section("Request") {
                    TextField("Title", text: $title)
                    Picker("Program tag", selection: $programTag) {
                        ForEach(Program.allCases) { p in
                            Text(p.rawValue).tag(p)
                        }
                    }
                    TextField("Skills needed (comma-separated)", text: $skillsText)
                    TextField("Description", text: $descriptionText, axis: .vertical)
                        .lineLimit(4 ... 10)
                    TextField("Contact email", text: $contactEmail)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    Toggle("Target deadline", isOn: $hasDeadline)
                    if hasDeadline {
                        DatePicker("Deadline", selection: $deadline, displayedComponents: .date)
                    }
                }
                }
            }
            .navigationTitle("New request")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        let skills = skillsText
                            .split(separator: ",")
                            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                            .filter { !$0.isEmpty }
                        Task {
                            await viewModel.createRequest(
                                title: title,
                                description: descriptionText,
                                neededSkills: skills,
                                programTag: programTag,
                                deadline: hasDeadline ? deadline : nil,
                                contactEmail: contactEmail
                            )
                            if viewModel.errorMessage == nil {
                                dismiss()
                            }
                        }
                    }
                    .disabled(!canPost)
                }
            }
            .alert("Error", isPresented: errorBinding) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var canPost: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !skillsText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !contactEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
