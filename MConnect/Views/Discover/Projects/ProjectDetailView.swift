//
//  ProjectDetailView.swift
//  MConnect
//

import SwiftUI

struct ProjectDetailView: View {
    let project: CompletedProject

    @Environment(\.openURL) private var openURL
    @State private var connectVM = ConnectViewModel()
    @State private var posterChatPayload: PosterChatPayload?

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                hero

                BrandHero(
                    eyebrow: "Projects",
                    title: project.title,
                    subtitle: "\(project.programTag.rawValue) · Posted \(project.postedAt.formatted(date: .abbreviated, time: .omitted))",
                    category: .projects,
                    textOnGradient: .white,
                    minHeight: project.imageURL == nil ? AppTheme.DetailHero.brandHeroWhenNoProjectImage : AppTheme.DetailHero.brandHeroWhenProjectImagePresent,
                    slotDescription: project.imageURL == nil ? "Project showcase hero artwork" : nil,
                    slotHeight: AppTheme.DetailHero.brandHeroSlotHeight
                )
                .padding(.horizontal, AppTheme.screenPadding)

                DetailContentCard {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        KeyValueRow(
                            systemImage: "graduationcap.fill",
                            label: "Program tag",
                            value: project.programTag.rawValue,
                            tint: AppTheme.projectsColor
                        )
                        KeyValueRow(
                            systemImage: "calendar",
                            label: "Posted",
                            value: project.postedAt.formatted(date: .abbreviated, time: .omitted),
                            tint: AppTheme.projectsColor
                        )
                        KeyValueRow(
                            systemImage: "hammer.fill",
                            label: "Tools",
                            value: project.toolsUsed.joined(separator: ", "),
                            tint: AppTheme.projectsColor
                        )

                        Divider()
                            .padding(.vertical, AppTheme.Spacing.xs)

                        Text(project.description)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)

                        if project.authorId != FirebaseManager.shared.currentUserId {
                            Button {
                                Task {
                                    let ctx = ChatPostContext(
                                        postId: project.id,
                                        postType: "project",
                                        postTitle: project.title,
                                        postSubtitle: project.programTag.rawValue
                                    )
                                    let draft = "Hey, loved your project \"\(project.title)\". Could I ask…"
                                    if let thread = await connectVM.openDirectThread(with: project.authorId, post: ctx) {
                                        posterChatPayload = PosterChatPayload(thread: thread, initialDraft: draft)
                                    }
                                }
                            } label: {
                                Label("Message poster", systemImage: "bubble.left.and.bubble.right")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .tint(AppTheme.projectsColor)
                            .padding(.top, AppTheme.Spacing.md)
                        }

                        if let link = resolvedProjectURL {
                            Button {
                                openURL(link)
                            } label: {
                                Label("Open project link", systemImage: "link.circle.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.projectsColor)
                            .padding(.top, AppTheme.Spacing.xs)
                        }
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.bottom, AppTheme.Layout.scrollBottomInset)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Project")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $posterChatPayload) { payload in
            NavigationStack {
                PosterChatContainer(viewModel: connectVM, thread: payload.thread, initialDraft: payload.initialDraft)
            }
        }
    }

    @ViewBuilder private var hero: some View {
        Group {
            if let imageURL = project.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        DesignerPlaceholderView(slotDescription: "project photo", minHeight: AppTheme.DetailHero.projectPhotoHeight, tint: AppTheme.projectsColor)
                    default:
                        ZStack {
                            Color(.tertiarySystemFill)
                            ProgressView()
                        }
                    }
                }
            } else {
                DesignerPlaceholderView(slotDescription: "project photo", minHeight: AppTheme.DetailHero.projectPhotoHeight, tint: AppTheme.projectsColor)
            }
        }
        .frame(height: AppTheme.DetailHero.projectPhotoHeight)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .padding(.horizontal, AppTheme.screenPadding)
    }

    private var resolvedProjectURL: URL? {
        guard let raw = project.projectURL?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else { return nil }
        if raw.hasPrefix("http://") || raw.hasPrefix("https://") {
            return URL(string: raw)
        }
        return URL(string: "https://\(raw)")
    }
}
