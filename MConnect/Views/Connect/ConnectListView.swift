//
//  ConnectListView.swift
//  MConnect
//

import SwiftUI

struct ConnectListView: View {
    @State private var viewModel = ConnectViewModel()
    @State private var showNotificationSettings = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let myThread = viewModel.myProgramThread {
                        NavigationLink {
                            ChatThreadView(
                                viewModel: viewModel,
                                thread: myThread,
                                initialDraft: nil,
                                onViewPostTap: nil
                            )
                        } label: {
                            programThreadRow(myThread)
                        }
                    } else {
                        Text("Setting up your program chat…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("MY PROGRAM")
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(AppTheme.brandMaroon)
                }

                Section {
                    if viewModel.directThreads.isEmpty {
                        Text("No direct messages yet")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.directThreads) { thread in
                            NavigationLink {
                                ChatThreadView(
                                    viewModel: viewModel,
                                    thread: thread,
                                    initialDraft: nil,
                                    onViewPostTap: nil
                                )
                            } label: {
                                directThreadRow(thread)
                            }
                        }
                    }
                } header: {
                    Text("DIRECT MESSAGES")
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(AppTheme.brandMaroon)
                }

                Section {
                    NavigationLink {
                        ProgramDirectoryView(viewModel: viewModel)
                    } label: {
                        Label("Message someone in another program", systemImage: "person.3.sequence")
                            .font(.body.weight(.medium))
                    }
                } header: {
                    Text("BROWSE")
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(AppTheme.brandMaroon)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Connect")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showNotificationSettings = true
                    } label: {
                        Image(systemName: "bell.badge")
                            .font(.body.weight(.medium))
                    }
                    .accessibilityLabel("Notification settings")
                }
            }
            .sheet(isPresented: $showNotificationSettings) {
                ConnectNotificationSettingsSheet(viewModel: viewModel)
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView()
                }
            }
            .task {
                await LocalNotificationManager.shared.requestAuthorizationIfNeeded()
                await viewModel.load()
            }
            .refreshable {
                await viewModel.load()
            }
            .alert("Error", isPresented: connectErrorBinding) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private func programThreadRow(_ thread: ChatThread) -> some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
            Image(systemName: "graduationcap.fill")
                .foregroundStyle(AppTheme.brandMaroon)
                .frame(width: 44, height: 44)
                .background(AppTheme.accentFill(AppTheme.brandMaroon, strength: .subtle), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(thread.title)
                    .font(.headline.weight(.semibold))
                    .lineLimit(2)
                Text("\(thread.participantIds.count) in this room")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                if let subtitle = subtitlePreview(for: thread) {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: AppTheme.Spacing.sm)
            trailingMeta(thread: thread)
        }
        .padding(.vertical, 2)
    }

    private func directThreadRow(_ thread: ChatThread) -> some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
            InitialsAvatarView(
                name: thread.title,
                size: 44,
                borderColor: AppTheme.brandMaroon.opacity(0.25)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(thread.title)
                    .font(.headline.weight(.semibold))
                    .lineLimit(1)
                if let pinned = thread.pinnedPost {
                    Text("About: \(pinned.postTitle)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.brandMaroon.opacity(0.9))
                        .lineLimit(1)
                }
                if let subtitle = subtitlePreview(for: thread) {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: AppTheme.Spacing.sm)
            trailingMeta(thread: thread)
        }
        .padding(.vertical, 2)
    }

    private func subtitlePreview(for thread: ChatThread) -> String? {
        if let preview = thread.lastMessagePreview?.trimmingCharacters(in: .whitespacesAndNewlines), !preview.isEmpty {
            return preview
        }
        guard let fallback = viewModel.messages(for: thread.id).last?.text else { return nil }
        let trimmed = fallback.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    @ViewBuilder
    private func trailingMeta(thread: ChatThread) -> some View {
        let unread = thread.unreadCountByUserId[viewModel.currentUser?.id ?? ""] ?? 0
        VStack(alignment: .trailing, spacing: 6) {
            Text(thread.lastMessageAt, style: .relative)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
            if unread > 0 {
                Text("\(unread)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.textOnBrand)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(AppTheme.brandMaroon, in: Capsule())
            }
        }
        .frame(minWidth: 52, alignment: .trailing)
    }

    private var connectErrorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

private struct ConnectNotificationSettingsSheet: View {
    @Bindable var viewModel: ConnectViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    Toggle("Messages", isOn: Binding(
                        get: { viewModel.notificationPreferences.notifyForMessages },
                        set: { enabled in
                            Task { await viewModel.setMessageNotifications(enabled) }
                        }
                    ))

                    Toggle("Posts for followed programs", isOn: Binding(
                        get: { viewModel.notificationPreferences.notifyForFollowedProgramPosts },
                        set: { enabled in
                            Task { await viewModel.setProgramPostNotifications(enabled) }
                        }
                    ))

                    Menu("Followed programs (\(viewModel.notificationPreferences.followedPrograms.count))") {
                        ForEach(Program.allCases) { program in
                            let followed = viewModel.notificationPreferences.followedPrograms.contains(program)
                            Button {
                                Task { await viewModel.toggleFollowedProgram(program) }
                            } label: {
                                Label(program.rawValue, systemImage: followed ? "checkmark.circle.fill" : "circle")
                            }
                        }
                    }

                    Button("Test post notification") {
                        Task { await viewModel.simulateFollowedProgramPostNotification() }
                    }
                    .foregroundStyle(AppTheme.brandMaroon)
                }
            }
            .navigationTitle("Notification settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ConnectListView()
}
