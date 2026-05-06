//
//  ProgramDirectoryView.swift
//  MConnect
//

import SwiftUI

struct ProgramDirectoryView: View {
    @Bindable var viewModel: ConnectViewModel

    @State private var searchText = ""
    @State private var memberCounts: [Program: Int] = [:]

    private var searchQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isSearching: Bool {
        !searchQuery.isEmpty
    }

    private var myProgram: Program? {
        viewModel.currentUser?.program
    }

    private var sortedPrograms: [Program] {
        let alpha = Program.allCases.sorted { $0.rawValue.localizedCaseInsensitiveCompare($1.rawValue) == .orderedAscending }
        guard let mine = myProgram else { return alpha }
        let rest = alpha.filter { $0 != mine }
        return [mine] + rest
    }

    /// Programs shown when searching (includes your program if it matches).
    private var searchResults: [Program] {
        sortedPrograms.filter { $0.rawValue.localizedCaseInsensitiveContains(searchQuery) }
    }

    /// Other programs only, A–Z—your program is pinned separately when not searching.
    private var otherProgramsAlphabetical: [Program] {
        let alpha = Program.allCases.sorted { $0.rawValue.localizedCaseInsensitiveCompare($1.rawValue) == .orderedAscending }
        guard let mine = myProgram else { return alpha }
        return alpha.filter { $0 != mine }
    }

    private var programsForMainList: [Program] {
        if isSearching {
            return searchResults
        }
        return otherProgramsAlphabetical
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: AppTheme.Layout.sectionGap) {
                if !isSearching, let mine = myProgram {
                    VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
                        Text("YOUR PROGRAM")
                            .font(AppTheme.eyebrow)
                            .foregroundStyle(AppTheme.brandMaroon)
                            .padding(.horizontal, AppTheme.screenPadding)

                        NavigationLink {
                            ProgramMembersView(program: mine, viewModel: viewModel)
                        } label: {
                            ProgramDirectoryCard(
                                program: mine,
                                memberCount: memberCounts[mine],
                                accentLeadingStripe: true
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, AppTheme.screenPadding)
                    }
                }

                VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
                    Text(isSearching ? "RESULTS" : "ALL PROGRAMS")
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(AppTheme.brandMaroon)
                        .padding(.horizontal, AppTheme.screenPadding)

                    LazyVStack(spacing: AppTheme.Spacing.md) {
                        ForEach(programsForMainList) { program in
                            NavigationLink {
                                ProgramMembersView(program: program, viewModel: viewModel)
                            } label: {
                                ProgramDirectoryCard(
                                    program: program,
                                    memberCount: memberCounts[program],
                                    accentLeadingStripe: false
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, AppTheme.screenPadding)
                }
            }
            .padding(.top, AppTheme.Spacing.md)
            .padding(.bottom, AppTheme.Layout.scrollBottomInset)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Browse programs")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .searchable(text: $searchText, prompt: "Search programs")
        .task {
            memberCounts = await viewModel.programMemberCounts()
        }
        .refreshable {
            memberCounts = await viewModel.programMemberCounts()
        }
    }
}

// MARK: - Program card (directory)

private struct ProgramDirectoryCard: View {
    let program: Program
    var memberCount: Int?
    var accentLeadingStripe: Bool

    private var countCaption: String {
        guard let n = memberCount else {
            return ""
        }
        if n == 0 {
            return "No peers yet"
        }
        return "\(n) student\(n == 1 ? "" : "s")"
    }

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            if accentLeadingStripe {
                Rectangle()
                    .fill(AppTheme.brandMaroon)
                    .frame(width: 4)
            }

            HStack(alignment: .center, spacing: AppTheme.Spacing.md) {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text(program.rawValue)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    if !countCaption.isEmpty {
                        Text(countCaption)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer(minLength: AppTheme.Spacing.sm)

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(AppTheme.Spacing.md)
        }
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}

struct ProgramMembersView: View {
    let program: Program
    @Bindable var viewModel: ConnectViewModel

    @State private var members: [AppUser] = []
    @State private var memberSearchText = ""
    @State private var posterChatPayload: PosterChatPayload?

    private var filteredMembers: [AppUser] {
        let q = memberSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return members }
        return members.filter {
            $0.name.localizedCaseInsensitiveContains(q)
                || $0.email.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        List {
            Section {
                Button {
                    Task {
                        if let thread = await viewModel.openProgramThread(for: program) {
                            posterChatPayload = PosterChatPayload(thread: thread, initialDraft: nil)
                        }
                    }
                } label: {
                    HStack(alignment: .center, spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "person.3.sequence.fill")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(AppTheme.brandMaroon)
                            .frame(width: 44, height: 44)
                            .background(AppTheme.accentFill(AppTheme.brandMaroon, strength: .subtle), in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Message whole program group")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text("\(program.rawValue) group chat")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .foregroundStyle(AppTheme.brandMaroon)
                    }
                }
                .buttonStyle(.plain)
            } header: {
                Text("GROUP CHAT")
                    .font(AppTheme.eyebrow)
                    .foregroundStyle(AppTheme.brandMaroon)
            }

            Section {
                if members.isEmpty {
                    ContentUnavailableView(
                        "No students yet",
                        systemImage: "person.3.sequence",
                        description: Text("No \(program.rawValue) students in the directory yet.")
                    )
                } else if filteredMembers.isEmpty {
                    ContentUnavailableView(
                        "No matches",
                        systemImage: "magnifyingglass",
                        description: Text("Try a different name or email.")
                    )
                } else {
                    ForEach(filteredMembers) { user in
                        Button {
                            Task {
                                if let t = await viewModel.openDirectThread(with: user.id, post: nil) {
                                    posterChatPayload = PosterChatPayload(thread: t, initialDraft: nil)
                                }
                            }
                        } label: {
                            HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                                InitialsAvatarView(
                                    name: user.name,
                                    size: 44,
                                    borderColor: AppTheme.brandMaroon.opacity(0.25)
                                )
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(user.name)
                                        .font(.headline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text(user.email)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                    if let line = bioFirstLine(user.bio) {
                                        Text(line)
                                            .font(.caption)
                                            .foregroundStyle(.tertiary)
                                            .lineLimit(2)
                                    }
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "bubble.left.and.bubble.right")
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 2)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            } header: {
                Text("MESSAGE SOMEONE")
                    .font(AppTheme.eyebrow)
                    .foregroundStyle(AppTheme.brandMaroon)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(program.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .searchable(text: $memberSearchText, prompt: "Search by name or email")
        .sheet(item: $posterChatPayload) { payload in
            NavigationStack {
                PosterChatContainer(viewModel: viewModel, thread: payload.thread, initialDraft: payload.initialDraft)
            }
        }
        .alert("Couldn't start chat", isPresented: connectVMChatErrorPresented) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task(id: program.id) {
            await loadMembers(force: false)
        }
        .refreshable {
            await loadMembers(force: true)
        }
    }

    private var connectVMChatErrorPresented: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }

    private func loadMembers(force: Bool) async {
        members = await viewModel.usersInProgram(program, forceReload: force)
    }

    private func bioFirstLine(_ bio: String) -> String? {
        let trimmed = bio.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let line = trimmed.split(separator: "\n", omittingEmptySubsequences: true).first.map(String.init) ?? trimmed
        let short = line.trimmingCharacters(in: .whitespacesAndNewlines)
        return short.isEmpty ? nil : short
    }
}
