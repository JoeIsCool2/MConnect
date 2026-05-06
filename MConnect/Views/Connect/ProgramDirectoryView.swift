//
//  ProgramDirectoryView.swift
//  MConnect
//

import SwiftUI

struct ProgramDirectoryView: View {
    @Bindable var viewModel: ConnectViewModel

    var body: some View {
        List {
            Section {
                ForEach(Program.allCases.sorted(by: { $0.rawValue < $1.rawValue })) { program in
                    NavigationLink(value: program) {
                        HStack(alignment: .center, spacing: AppTheme.Spacing.sm) {
                            Text(program.rawValue)
                                .font(.body.weight(.medium))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            if program == viewModel.currentUser?.program {
                                Text("Your program")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(AppTheme.brandMaroon)
                                    .padding(.horizontal, AppTheme.Spacing.sm)
                                    .padding(.vertical, AppTheme.Spacing.xs)
                                    .background(AppTheme.accentFill(AppTheme.brandMaroon, strength: .subtle), in: Capsule())
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }
            } header: {
                Text("PROGRAMS")
                    .font(AppTheme.eyebrow)
                    .foregroundStyle(AppTheme.brandMaroon)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Browse programs")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .navigationDestination(for: Program.self) { program in
            ProgramMembersView(program: program, viewModel: viewModel)
        }
    }
}

struct ProgramMembersView: View {
    let program: Program
    @Bindable var viewModel: ConnectViewModel

    @State private var members: [AppUser] = []
    @State private var threadToOpen: ChatThread?

    var body: some View {
        List {
            Section {
                if members.isEmpty {
                    ContentUnavailableView(
                        "No students yet",
                        systemImage: "person.3.sequence",
                        description: Text("Demo data will show peers in this program when available.")
                    )
                } else {
                    ForEach(members) { user in
                        Button {
                            Task {
                                if let t = await viewModel.openDirectThread(with: user.id, post: nil) {
                                    threadToOpen = t
                                }
                            }
                        } label: {
                            HStack(alignment: .center, spacing: AppTheme.Spacing.sm) {
                                InitialsAvatarView(
                                    name: user.name,
                                    size: 44,
                                    borderColor: AppTheme.brandMaroon.opacity(0.25)
                                )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(user.name)
                                        .font(.headline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text(user.email)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "bubble.left.and.bubble.right")
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(.tertiary)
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
        .navigationDestination(item: $threadToOpen) { thread in
            ChatThreadView(
                viewModel: viewModel,
                thread: thread,
                initialDraft: nil,
                onViewPostTap: nil
            )
        }
        .task(id: program.id) {
            members = await viewModel.usersInProgram(program)
        }
    }
}
