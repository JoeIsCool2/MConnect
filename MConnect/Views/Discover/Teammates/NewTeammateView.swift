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

    private enum Field: Hashable {
        case title, skills, description, contact
    }

    @FocusState private var focusedField: Field?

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
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .skills }
                        Picker("Program tag", selection: $programTag) {
                            ForEach(Program.allCases) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                        TextField("Skills needed (comma-separated)", text: $skillsText)
                            .focused($focusedField, equals: .skills)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .description }
                        TextField("Description", text: $descriptionText, axis: .vertical)
                            .focused($focusedField, equals: .description)
                            .lineLimit(4 ... 10)
                        TextField("Contact email", text: $contactEmail)
                            .focused($focusedField, equals: .contact)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .submitLabel(.done)
                            .onSubmit { focusedField = nil }
                        Toggle("Target deadline", isOn: $hasDeadline)
                        if hasDeadline {
                            DatePicker("Deadline", selection: $deadline, displayedComponents: .date)
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("New request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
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
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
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
