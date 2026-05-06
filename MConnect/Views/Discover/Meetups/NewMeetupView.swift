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

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ComposeHeaderStrip(segment: .meetups, title: "New meetup", subtitle: "Pick a vibe, snack spot, or study nook.")
                Form {
                Section("Meetup") {
                    TextField("Title", text: $title)
                    TextField("Location", text: $location)
                    DatePicker("Date & time", selection: $date)
                    Picker("Program tag", selection: $programTag) {
                        ForEach(Program.allCases) { p in
                            Text(p.rawValue).tag(p)
                        }
                    }
                }
                Section("Details") {
                    TextField("Description", text: $descriptionText, axis: .vertical)
                        .lineLimit(3 ... 8)
                    TextField("Contact email", text: $contactEmail)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                }
                }
            }
            .navigationTitle("New meetup")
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
