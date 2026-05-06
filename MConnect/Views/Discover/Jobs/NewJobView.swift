//
//  NewJobView.swift
//  MConnect
//

import SwiftUI

struct NewJobView: View {
    @Bindable var viewModel: JobsViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var role = ""
    @State private var company = ""
    @State private var location = ""
    @State private var programTag: Program = .iosAppDevelopment
    @State private var descriptionText = ""
    @State private var contactEmail = ""
    @State private var hasDeadline = false
    @State private var deadline = Date()

    private enum Field: Hashable {
        case title, role, company, location, description, contact
    }

    @FocusState private var focusedField: Field?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ComposeHeaderStrip(
                    segment: .jobs,
                    title: "Share an opening",
                    subtitle: "Something you found, won’t pursue, or that fits another program—not official MTECH HR."
                )
                Form {
                    Section("Opening") {
                        TextField("Title", text: $title, prompt: Text("e.g. Part-time lab assistant"))
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .role }
                        TextField("Role / title", text: $role, prompt: Text("What the employer calls the role"))
                            .focused($focusedField, equals: .role)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .company }
                        TextField("Company or team", text: $company)
                            .focused($focusedField, equals: .company)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .location }
                        TextField("Location", text: $location)
                            .focused($focusedField, equals: .location)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .description }
                        Picker("Best for program", selection: $programTag) {
                            ForEach(Program.allCases) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                    }
                    Section("Details") {
                        TextField("How you found it & why you’re sharing", text: $descriptionText, axis: .vertical)
                            .focused($focusedField, equals: .description)
                            .lineLimit(3 ... 8)
                        TextField("Contact email", text: $contactEmail)
                            .focused($focusedField, equals: .contact)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .submitLabel(.done)
                            .onSubmit { focusedField = nil }
                        Toggle("Application deadline", isOn: $hasDeadline)
                        if hasDeadline {
                            DatePicker("Deadline", selection: $deadline, displayedComponents: .date)
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Share opening")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Share") {
                        Task {
                            await viewModel.createJob(
                                title: title,
                                role: role,
                                company: company,
                                location: location,
                                programTag: programTag,
                                description: descriptionText,
                                contactEmail: contactEmail,
                                deadline: hasDeadline ? deadline : nil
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
            && !role.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !company.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !contactEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
