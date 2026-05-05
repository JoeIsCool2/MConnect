//
//  ProfileView.swift
//  MConnect
//

import SwiftUI

struct ProfileView: View {
    let authViewModel: AuthViewModel
    @State private var viewModel = ProfileViewModel()
    @State private var showEditProfile = false

    var body: some View {
        NavigationStack {
            List {
                if let user = viewModel.user {
                    Section {
                        HStack(alignment: .top, spacing: 14) {
                            InitialsAvatarView(name: user.name, size: 64)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(user.name)
                                    .font(.title2.weight(.semibold))
                                Text(user.program.rawValue)
                                    .font(.subheadline.weight(.medium))
                                Text(user.email)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                Text(user.bio)
                                    .font(.body)
                                Text("Skills: \(user.skills.joined(separator: ", "))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("My jobs") {
                    if viewModel.myJobs.isEmpty {
                        Text("None yet").foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.myJobs) { job in
                            NavigationLink {
                                JobDetailView(job: job)
                            } label: {
                                Text(job.title)
                            }
                        }
                    }
                }

                Section("My completed projects") {
                    if viewModel.myProjects.isEmpty {
                        Text("None yet").foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.myProjects) { project in
                            NavigationLink {
                                ProjectDetailView(project: project)
                            } label: {
                                Text(project.title)
                            }
                        }
                    }
                }

                Section("My teammate requests") {
                    if viewModel.myTeammates.isEmpty {
                        Text("None yet").foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.myTeammates) { request in
                            NavigationLink {
                                TeammateDetailView(request: request)
                            } label: {
                                Text(request.title)
                            }
                        }
                    }
                }

                Section("My meetups") {
                    if viewModel.myMeetups.isEmpty {
                        Text("None yet").foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.myMeetups) { meetup in
                            NavigationLink {
                                MeetupDetailView(meetup: meetup)
                            } label: {
                                Text(meetup.title)
                            }
                        }
                    }
                }

                Section {
                    Button("Reset demo data", role: .destructive) {
                        FirebaseManager.shared.resetDemoData()
                    }
                } footer: {
                    Text("Clears local demo data and signs you out.")
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") {
                        showEditProfile = true
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Sign out") {
                        authViewModel.signOut()
                    }
                }
            }
            .sheet(isPresented: $showEditProfile, onDismiss: {
                Task {
                    await viewModel.load()
                }
            }) {
                ProfileEditView(authViewModel: authViewModel)
            }
            .task {
                await viewModel.load()
            }
            .refreshable {
                await viewModel.load()
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView()
                }
            }
            .alert("Error", isPresented: profileErrorBinding) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var profileErrorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
