//
//  PosterChatContainer.swift
//  MConnect
//

import SwiftUI

/// Wraps `ChatThreadView` when opened from a post so "View post" dismisses the sheet.
struct PosterChatPayload: Identifiable {
    let thread: ChatThread
    let initialDraft: String?
    var id: String { thread.id }
}

struct PosterChatContainer: View {
    @Bindable var viewModel: ConnectViewModel
    let thread: ChatThread
    var initialDraft: String?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ChatThreadView(
            viewModel: viewModel,
            thread: thread,
            initialDraft: initialDraft,
            onViewPostTap: { dismiss() }
        )
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") {
                    dismiss()
                }
            }
        }
    }
}
