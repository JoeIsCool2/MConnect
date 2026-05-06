//
//  NewMeetupView.swift
//  MConnect
//

import SwiftUI

struct NewMeetupView: View {
    @Bindable var viewModel: MeetupsViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var descriptionText = ""
    @State private var location = ""
    @State private var date = Date()
    @State private var programTag: Program = .iosAppDevelopment
    @State private var contactEmail = ""

    private enum Field: Hashable {
        case title, location, description, contact
    }

    @FocusState private var focusedField: Field?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ComposeHeaderStrip(segment: .meetups, title: "New meetup", subtitle: "Pick a vibe, snack spot, or study nook.")
                Form {
                    Section("Meetup") {
                        TextField("Title", text: $title)
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .location }
                        TextField("Location", text: $location)
                            .focused($focusedField, equals: .location)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .description }
                        DatePicker("Date & time", selection: $date)
                        Picker("Program tag", selection: $programTag) {
                            ForEach(Program.allCases) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                    }
                    Section("Details") {
                        TextField("Description", text: $descriptionText, axis: .vertical)
                            .focused($focusedField, equals: .description)
                            .lineLimit(3 ... 8)
                        TextField("Contact email", text: $contactEmail)
                            .focused($focusedField, equals: .contact)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .submitLabel(.done)
                            .onSubmit { focusedField = nil }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("New meetup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        Task {
                            await viewModel.createMeetup(
                                title: title,
                                description: descriptionText,
                                location: location,
                                date: date,
                                programTag: programTag,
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
