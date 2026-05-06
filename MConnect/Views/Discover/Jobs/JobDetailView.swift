//
//  JobDetailView.swift
//  MConnect
//

import SwiftUI

struct JobDetailView: View {
    let job: JobListing

    @State private var connectVM = ConnectViewModel()
    @State private var posterChatPayload: PosterChatPayload?

    private var isOwnPost: Bool {
        job.authorId == FirebaseManager.shared.currentUserId
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                BrandHero(
                    eyebrow: "Shared opening",
                    title: job.title,
                    subtitle: "\(job.role) · \(job.company)",
                    category: .jobs,
                    backgroundImageAsset: "hero_jobs",
                    minHeight: 240,
                    slotDescription: nil
                )
                .padding(.horizontal, AppTheme.screenPadding)

                DetailContentCard {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        KeyValueRow(systemImage: "mappin.and.ellipse", label: "Location", value: job.location, tint: AppTheme.jobsColor)
                        KeyValueRow(systemImage: "building.2.fill", label: "Company", value: job.company, tint: AppTheme.jobsColor)
                        KeyValueRow(systemImage: "person.text.rectangle", label: "Role", value: job.role, tint: AppTheme.jobsColor)
                        KeyValueRow(systemImage: "graduationcap.fill", label: "Best for program", value: job.programTag.rawValue, tint: AppTheme.jobsColor)
                        if let deadline = job.deadline {
                            KeyValueRow(systemImage: "flag.fill", label: "Apply by", value: deadline.formatted(date: .abbreviated, time: .omitted), tint: AppTheme.jobsColor)
                        }

                        Divider()
                            .padding(.vertical, AppTheme.Spacing.xs)

                        Text(job.description)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Button {
                            guard !isOwnPost else { return }
                            Task {
                                let ctx = ChatPostContext(
                                    postId: job.id,
                                    postType: "job",
                                    postTitle: job.title,
                                    postSubtitle: "\(job.role) · \(job.company)"
                                )
                                let draft = "Hi — about your shared opening \"\(job.title)\"…"
                                if let thread = await connectVM.openDirectThread(with: job.authorId, post: ctx) {
                                    posterChatPayload = PosterChatPayload(thread: thread, initialDraft: draft)
                                }
                            }
                        } label: {
                            Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .tint(AppTheme.jobsColor)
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
        .navigationTitle("Shared opening")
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
