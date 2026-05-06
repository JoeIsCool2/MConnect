//
//  TeammateDetailView.swift
//  MConnect
//

import SwiftUI

struct TeammateDetailView: View {
    let request: TeammateRequest

    @State private var connectVM = ConnectViewModel()
    @State private var posterChatPayload: PosterChatPayload?

    private var isOwnPost: Bool {
        request.authorId == FirebaseManager.shared.currentUserId
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                BrandHero(
                    eyebrow: "Teammates",
                    title: request.title,
                    subtitle: request.programTag.rawValue,
                    category: .teammates,
                    backgroundImageAsset: "hero_teammates",
                    minHeight: 240,
                    slotDescription: nil
                )
                .padding(.horizontal, AppTheme.screenPadding)

                DetailContentCard {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        KeyValueRow(
                            systemImage: "wrench.and.screwdriver.fill",
                            label: "Skills needed",
                            value: request.neededSkills.joined(separator: ", "),
                            tint: AppTheme.teammatesColor
                        )
                        KeyValueRow(
                            systemImage: "graduationcap.fill",
                            label: "Program tag",
                            value: request.programTag.rawValue,
                            tint: AppTheme.teammatesColor
                        )
                        if let deadline = request.deadline {
                            KeyValueRow(
                                systemImage: "flag.fill",
                                label: "Target deadline",
                                value: deadline.formatted(date: .abbreviated, time: .omitted),
                                tint: AppTheme.teammatesColor
                            )
                        }

                        Divider()
                            .padding(.vertical, AppTheme.Spacing.xs)

                        Text(request.description)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)

                        Button {
                            guard !isOwnPost else { return }
                            Task {
                                let skills = request.neededSkills.joined(separator: ", ")
                                let ctx = ChatPostContext(
                                    postId: request.id,
                                    postType: "teammate",
                                    postTitle: request.title,
                                    postSubtitle: skills
                                )
                                let draft = "Hi — saw your teammate request \"\(request.title)\". I might be a fit because…"
                                if let thread = await connectVM.openDirectThread(with: request.authorId, post: ctx) {
                                    posterChatPayload = PosterChatPayload(thread: thread, initialDraft: draft)
                                }
                            }
                        } label: {
                            Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .tint(AppTheme.teammatesColor)
                        .disabled(isOwnPost)
                        .padding(.top, AppTheme.Spacing.md)
                        .accessibilityHint(isOwnPost ? "You posted this" : "Message the poster")
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.bottom, AppTheme.Layout.scrollBottomInset)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Teammates")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(item: $posterChatPayload) { payload in
            NavigationStack {
                PosterChatContainer(viewModel: connectVM, thread: payload.thread, initialDraft: payload.initialDraft)
            }
        }
        .alert("Couldn't start chat", isPresented: connectVMChatErrorPresented) {
            Button("OK", role: .cancel) { connectVM.errorMessage = nil }
        } message: {
            Text(connectVM.errorMessage ?? "")
        }
    }

    private var connectVMChatErrorPresented: Binding<Bool> {
        Binding(
            get: { connectVM.errorMessage != nil },
            set: { if !$0 { connectVM.errorMessage = nil } }
        )
    }
}
