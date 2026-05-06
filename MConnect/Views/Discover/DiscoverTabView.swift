//
//  DiscoverTabView.swift
//  MConnect
//

import SwiftUI

enum DiscoverSegment: String, CaseIterable {
    /// Student-shared openings (found elsewhere, wrong program, or passing along)—not official MTECH HR postings.
    case jobs = "Shared jobs"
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
            ScrollView {
                VStack(spacing: 0) {
                    ZStack(alignment: .top) {
                        LinearGradient(
                            colors: [
                                AppTheme.categoryColor(for: segment).opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: AppTheme.Layout.discoverHeaderGradientHeight)
                        .frame(maxWidth: .infinity)
                        .allowsHitTesting(false)

                        VStack(spacing: AppTheme.Layout.headerClusterSpacing) {
                            DiscoverSegmentedSwitcher(selection: $segment)
                                .padding(.top, AppTheme.Spacing.xs)

                            DiscoverHeroStrip(
                                segment: segment,
                                totalCount: heroCount,
                                highlightSubtitle: heroHighlight
                            )
                        }
                    }

                    DemoModeBanner()
                        .padding(.horizontal, AppTheme.screenPadding)
                        .padding(.top, AppTheme.Layout.feedTopInset)

                    Group {
                        switch segment {
                        case .jobs:
                            JobsListView(viewModel: jobsVM, segment: .jobs, onCompose: { composeKind = .job })
                        case .projects:
                            ProjectsListView(viewModel: projectsVM, segment: .projects, onCompose: { composeKind = .project })
                        case .teammates:
                            TeammatesListView(viewModel: teammatesVM, segment: .teammates, onCompose: { composeKind = .teammate })
                        case .meetups:
                            MeetupsListView(viewModel: meetupsVM, segment: .meetups, onCompose: { composeKind = .meetup })
                        }
                    }
                    .tint(AppTheme.categoryColor(for: segment))
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: segment)
                    .padding(.top, AppTheme.Spacing.sm)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .searchable(text: searchBinding, prompt: searchPrompt)
            .refreshable {
                await refreshCurrentSegment()
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showComposePick = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(AppTheme.brandWhite)
                            .frame(width: 34, height: 34)
                            .background(AppTheme.brandMaroon, in: Circle())
                    }
                    .accessibilityLabel("Create post")
                }
            }
            .confirmationDialog("Create", isPresented: $showComposePick, titleVisibility: .visible) {
                Button("Shared job opening") { composeKind = .job }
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
            .alert("Error", isPresented: errorAlertPresented) {
                Button("OK", role: .cancel) {
                    clearCurrentError()
                }
            } message: {
                Text(currentErrorMessage ?? "")
            }
            .overlay {
                if isSegmentLoading {
                    ProgressView()
                }
            }
        }
    }

    private var heroCount: Int {
        switch segment {
        case .jobs: jobsVM.filteredJobs.count
        case .projects: projectsVM.filteredProjects.count
        case .teammates: teammatesVM.filteredRequests.count
        case .meetups: meetupsVM.filteredMeetups.count
        }
    }

    private var heroHighlight: String? {
        let now = Date()
        let weekEnd = now.addingTimeInterval(7 * 86400)
        switch segment {
        case .jobs:
            let n = jobsVM.filteredJobs.filter {
                guard let d = $0.deadline else { return false }
                return d >= now && d <= weekEnd
            }.count
            return n > 0 ? "\(n) closing this week" : nil
        case .projects:
            let weekAgo = now.addingTimeInterval(-7 * 86400)
            let n = projectsVM.filteredProjects.filter { $0.postedAt >= weekAgo }.count
            return n > 0 ? "\(n) added this week" : nil
        case .teammates:
            let n = teammatesVM.filteredRequests.filter { $0.isOpen }.count
            return n > 0 ? "\(n) open now" : nil
        case .meetups:
            let n = meetupsVM.filteredMeetups.filter { $0.date >= now && $0.date <= weekEnd }.count
            return n > 0 ? "\(n) happening this week" : nil
        }
    }

    private var searchBinding: Binding<String> {
        switch segment {
        case .jobs:
            Binding(get: { jobsVM.searchText }, set: { jobsVM.searchText = $0 })
        case .projects:
            Binding(get: { projectsVM.searchText }, set: { projectsVM.searchText = $0 })
        case .teammates:
            Binding(get: { teammatesVM.searchText }, set: { teammatesVM.searchText = $0 })
        case .meetups:
            Binding(get: { meetupsVM.searchText }, set: { meetupsVM.searchText = $0 })
        }
    }

    private var searchPrompt: String {
        switch segment {
        case .jobs: "Search shared openings"
        case .projects: "Search projects"
        case .teammates: "Search requests"
        case .meetups: "Search meetups"
        }
    }

    private var isSegmentLoading: Bool {
        switch segment {
        case .jobs: jobsVM.isLoading
        case .projects: projectsVM.isLoading
        case .teammates: teammatesVM.isLoading
        case .meetups: meetupsVM.isLoading
        }
    }

    private var currentErrorMessage: String? {
        switch segment {
        case .jobs: jobsVM.errorMessage
        case .projects: projectsVM.errorMessage
        case .teammates: teammatesVM.errorMessage
        case .meetups: meetupsVM.errorMessage
        }
    }

    private var errorAlertPresented: Binding<Bool> {
        Binding(
            get: { currentErrorMessage != nil },
            set: { if !$0 { clearCurrentError() } }
        )
    }

    private func clearCurrentError() {
        switch segment {
        case .jobs: jobsVM.errorMessage = nil
        case .projects: projectsVM.errorMessage = nil
        case .teammates: teammatesVM.errorMessage = nil
        case .meetups: meetupsVM.errorMessage = nil
        }
    }

    private func refreshCurrentSegment() async {
        switch segment {
        case .jobs: await jobsVM.loadJobs()
        case .projects: await projectsVM.loadProjects()
        case .teammates: await teammatesVM.loadRequests()
        case .meetups: await meetupsVM.loadMeetups()
        }
    }
}
