//
//  ChatThreadView.swift
//  MConnect
//

import SwiftUI

struct ChatThreadView: View {
    @Bindable var viewModel: ConnectViewModel
    let thread: ChatThread
    var initialDraft: String? = nil
    var onViewPostTap: (() -> Void)? = nil

    @State private var draft = ""
    @State private var didApplyInitialDraft = false
    @State private var didInitialScroll = false
    @FocusState private var composerFocused: Bool

    private enum ChatRow: Identifiable {
        case dayMarker(id: String, label: String)
        case bubble(ChatMessage, showSenderName: Bool)

        var id: String {
            switch self {
            case .dayMarker(let id, _): return id
            case .bubble(let m, _): return m.id
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let pinned = thread.pinnedPost {
                PostContextCard(context: pinned, onViewPost: onViewPostTap)
                    .padding(.horizontal, AppTheme.screenPadding)
                    .padding(.top, AppTheme.Spacing.sm)
                    .padding(.bottom, AppTheme.Spacing.xs)
            }

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: AppTheme.Spacing.sm) {
                        let messages = viewModel.messages(for: thread.id)
                        if messages.isEmpty {
                            ContentUnavailableView(
                                "No messages yet",
                                systemImage: "bubble.left.and.bubble.right",
                                description: Text("Say hi to start the conversation.")
                            )
                            .padding(.top, AppTheme.Spacing.xxl)
                        }

                        ForEach(chatRows(from: messages)) { row in
                            switch row {
                            case .dayMarker(_, let label):
                                ChatDateSeparator(text: label)
                            case .bubble(let message, let showSenderName):
                                messageBubble(message, showSenderName: showSenderName)
                                    .id(message.id)
                            }
                        }
                    }
                    .padding(.horizontal, AppTheme.screenPadding)
                    .padding(.vertical, AppTheme.Spacing.md)
                }
                .scrollDismissesKeyboard(.interactively)
                .background(Color(.systemGroupedBackground))
                .onChange(of: viewModel.messages(for: thread.id).count) { oldCount, newCount in
                    guard let lastId = viewModel.messages(for: thread.id).last?.id else { return }
                    if !didInitialScroll && newCount > 0 {
                        proxy.scrollTo(lastId, anchor: .bottom)
                        didInitialScroll = true
                        return
                    }
                    if newCount > oldCount {
                        withAnimation(.smooth(duration: 0.25)) {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            messageComposer
        }
        .navigationTitle(thread.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .task {
            await viewModel.loadMessages(for: thread.id)
        }
        .onDisappear {
            viewModel.endMessagesListener(for: thread.id)
        }
        .onAppear {
            if !didApplyInitialDraft, let initial = initialDraft, !initial.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                draft = initial
                didApplyInitialDraft = true
            }
        }
    }

    private var messageComposer: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppTheme.cardHairline)
                .frame(height: 1)

            HStack(spacing: AppTheme.Spacing.sm) {
                TextField("Message…", text: $draft, axis: .vertical)
                    .focused($composerFocused)
                    .lineLimit(1 ... 4)
                    .padding(.horizontal, AppTheme.Field.horizontalPadding)
                    .padding(.vertical, AppTheme.Field.verticalPadding)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous)
                            .strokeBorder(AppTheme.brandChromeOutline, lineWidth: 1)
                    )

                Button("Send") {
                    let text = draft
                    draft = ""
                    Task { await viewModel.sendMessage(text: text, threadId: thread.id) }
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.brandMaroon)
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, AppTheme.screenPadding)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(Color(.systemBackground))
        }
    }

    private func chatRows(from messages: [ChatMessage]) -> [ChatRow] {
        let cal = Calendar.current
        var rows: [ChatRow] = []
        var lastDayStart: Date?
        var lastSenderId: String?

        for message in messages {
            let dayStart = cal.startOfDay(for: message.sentAt)
            if lastDayStart == nil || dayStart != lastDayStart {
                let label = message.sentAt.formatted(date: .abbreviated, time: .omitted)
                rows.append(.dayMarker(id: "day-\(dayStart.timeIntervalSince1970)", label: label))
                lastSenderId = nil
            }
            lastDayStart = dayStart

            let showSenderName = (lastSenderId != message.senderId)
            rows.append(.bubble(message, showSenderName: showSenderName))
            lastSenderId = message.senderId
        }
        return rows
    }

    @ViewBuilder
    private func messageBubble(_ message: ChatMessage, showSenderName: Bool) -> some View {
        let mine = message.senderId == viewModel.currentUser?.id
        HStack(alignment: .bottom) {
            if mine { Spacer(minLength: 40) }
            VStack(alignment: mine ? .trailing : .leading, spacing: AppTheme.Spacing.xs) {
                if !mine, showSenderName {
                    Text(message.senderName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(message.text)
                    .font(.body)
                    .padding(.horizontal, AppTheme.Spacing.md)
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .background(
                        mine ? AppTheme.brandMaroon : Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    )
                    .foregroundStyle(mine ? AppTheme.textOnBrand : .primary)
                Text(message.sentAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            if !mine { Spacer(minLength: 40) }
        }
    }
}
