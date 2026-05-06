//
//  JobDetailView.swift
//  MConnect
//

import SwiftUI

struct JobDetailView: View {
    let job: JobListing

    @State private var connectVM = ConnectViewModel()
    @State private var posterChatPayload: PosterChatPayload?

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                BrandHero(
                    eyebrow: "Shared opening",
                    title: job.title,
                    subtitle: "\(job.role) · \(job.company)",
                    category: .jobs,
                    minHeight: 240,
                    slotDescription: "Shared job detail artwork"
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

                        if job.authorId != FirebaseManager.shared.currentUserId {
                            Button {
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
                                Label("Message poster", systemImage: "bubble.left.and.bubble.right")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .tint(AppTheme.jobsColor)
                            .padding(.top, AppTheme.Spacing.md)
                        }

                        ContactButton(
                            email: job.contactEmail,
                            subject: "Re: \(job.title)"
                        )
                        .padding(.top, AppTheme.Spacing.sm)
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.bottom, AppTheme.Layout.scrollBottomInset)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Shared opening")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $posterChatPayload) { payload in
            NavigationStack {
                PosterChatContainer(viewModel: connectVM, thread: payload.thread, initialDraft: payload.initialDraft)
            }
        }
    }
}
