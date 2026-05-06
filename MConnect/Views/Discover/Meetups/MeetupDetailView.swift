//
//  MeetupDetailView.swift
//  MConnect
//

import SwiftUI

struct MeetupDetailView: View {
    let meetup: Meetup

    @Environment(\.openURL) private var openURL
    @State private var connectVM = ConnectViewModel()
    @State private var posterChatPayload: PosterChatPayload?

    private var isOwnPost: Bool {
        meetup.authorId == FirebaseManager.shared.currentUserId
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                BrandHero(
                    eyebrow: "Meetups",
                    title: meetup.title,
                    subtitle: meetup.date.formatted(date: .complete, time: .shortened),
                    category: .meetups,
                    backgroundImageAsset: "hero_meetups",
                    minHeight: 240,
                    slotDescription: nil
                )
                .padding(.horizontal, AppTheme.screenPadding)

                DetailContentCard {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        KeyValueRow(systemImage: "mappin.and.ellipse", label: "Location", value: meetup.location, tint: AppTheme.meetupsColor)
                        KeyValueRow(
                            systemImage: "graduationcap.fill",
                            label: "Program tag",
                            value: meetup.programTag.rawValue,
                            tint: AppTheme.meetupsColor
                        )

                        Divider()
                            .padding(.vertical, AppTheme.Spacing.xs)

                        Text(meetup.description)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)

                        Button {
                            let encoded = meetup.location.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                            if let url = URL(string: "https://maps.apple.com/?q=\(encoded)") {
                                openURL(url)
                            }
                        } label: {
                            Label("Open in Maps", systemImage: "map.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(AppTheme.meetupsColor)
                        .padding(.top, AppTheme.Spacing.md)

                        Button {
                            guard !isOwnPost else { return }
                            Task {
                                let when = meetup.date.formatted(date: .abbreviated, time: .shortened)
                                let ctx = ChatPostContext(
                                    postId: meetup.id,
                                    postType: "meetup",
                                    postTitle: meetup.title,
                                    postSubtitle: "\(meetup.location) · \(when)"
                                )
                                let draft = "Hi — planning to come to \"\(meetup.title)\". Quick question…"
                                if let thread = await connectVM.openDirectThread(with: meetup.authorId, post: ctx) {
                                    posterChatPayload = PosterChatPayload(thread: thread, initialDraft: draft)
                                }
                            }
                        } label: {
                            Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .tint(AppTheme.meetupsColor)
                        .disabled(isOwnPost)
                        .padding(.top, AppTheme.Spacing.sm)
                        .accessibilityHint(isOwnPost ? "You posted this" : "Message the poster")
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.bottom, AppTheme.Layout.scrollBottomInset)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Meetup")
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
