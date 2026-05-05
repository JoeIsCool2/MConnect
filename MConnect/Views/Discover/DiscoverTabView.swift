//
//  DiscoverTabView.swift
//  MConnect
//

import SwiftUI

enum DiscoverSegment: String, CaseIterable {
    case jobs = "Jobs"
    case projects = "Projects"
    case teammates = "Teammates"
    case meetups = "Meetups"
}

enum ComposeKind: String, Identifiable {
    case job
    case project
    case teammate
    case meetup

    var id: String { rawValue }
}

struct DiscoverTabView: View {
    @State private var segment: DiscoverSegment = .jobs
    @State private var jobsVM = JobsViewModel()
    @State private var projectsVM = ProjectsViewModel()
    @State private var teammatesVM = TeammatesViewModel()
    @State private var meetupsVM = MeetupsViewModel()

    @State private var showComposePick = false
    @State private var composeKind: ComposeKind?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $segment) {
                    ForEach(DiscoverSegment.allCases, id: \.self) { seg in
                        Text(seg.rawValue).tag(seg)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                Group {
                    switch segment {
                    case .jobs:
                        JobsListView(viewModel: jobsVM)
                    case .projects:
                        ProjectsListView(viewModel: projectsVM)
                    case .teammates:
                        TeammatesListView(viewModel: teammatesVM)
                    case .meetups:
                        MeetupsListView(viewModel: meetupsVM)
                    }
                }
            }
            .navigationTitle("Discover")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showComposePick = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .confirmationDialog("Create", isPresented: $showComposePick, titleVisibility: .visible) {
                Button("Job listing") { composeKind = .job }
                Button("Completed project") { composeKind = .project }
                Button("Teammate request") { composeKind = .teammate }
                Button("Meetup") { composeKind = .meetup }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(item: $composeKind) { kind in
                switch kind {
                case .job:
                    NewJobView(viewModel: jobsVM)
                case .project:
                    NewProjectView(viewModel: projectsVM)
                case .teammate:
                    NewTeammateView(viewModel: teammatesVM)
                case .meetup:
                    NewMeetupView(viewModel: meetupsVM)
                }
            }
            .task {
                await jobsVM.loadJobs()
                await projectsVM.loadProjects()
                await teammatesVM.loadRequests()
                await meetupsVM.loadMeetups()
            }
            .onChange(of: segment) { _, newValue in
                Task {
                    switch newValue {
                    case .jobs: await jobsVM.loadJobs()
                    case .projects: await projectsVM.loadProjects()
                    case .teammates: await teammatesVM.loadRequests()
                    case .meetups: await meetupsVM.loadMeetups()
                    }
                }
            }
        }
    }
}
