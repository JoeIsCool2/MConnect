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

    private var isOwnPost: Bool {
        project.authorId == FirebaseManager.shared.currentUserId
    }

    /// True when we show a real photo strip (embedded base64 or remote URL), not only the category hero.
    private var hasProjectVisual: Bool {
        if let d = project.imageData, !d.isEmpty { return true }
        if let s = project.imageURL, let url = URL(string: s) {
            return url.scheme == "http" || url.scheme == "https"
        }
        return false
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                hero

                BrandHero(
                    eyebrow: "Projects",
                    title: project.title,
                    subtitle: "\(project.programTag.rawValue) · Posted \(project.postedAt.formatted(date: .abbreviated, time: .omitted))",
                    category: .projects,
                    backgroundImageAsset: hasProjectVisual ? nil : "hero_projects",
                    textOnGradient: .white,
                    minHeight: hasProjectVisual ? AppTheme.DetailHero.brandHeroWhenProjectImagePresent : AppTheme.DetailHero.brandHeroWhenNoProjectImage,
                    slotDescription: nil,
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

                        if let link = resolvedProjectURL {
                            Button {
                                openURL(link)
                            } label: {
                                Label("Open project link", systemImage: "link.circle.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.projectsColor)
                            .padding(.top, AppTheme.Spacing.md)
                        }

                        Button {
                            guard !isOwnPost else { return }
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
                            Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .tint(AppTheme.projectsColor)
                        .disabled(isOwnPost)
                        .padding(.top, resolvedProjectURL != nil ? AppTheme.Spacing.sm : AppTheme.Spacing.md)
                        .accessibilityHint(isOwnPost ? "You posted this" : "Message the poster")
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.bottom, AppTheme.Layout.scrollBottomInset)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Project")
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

    @ViewBuilder private var hero: some View {
        ZStack {
            Color(.secondarySystemBackground)
            ProjectImageView(imageData: project.imageData, imageURL: project.imageURL, contentMode: .fit) {
                DesignerPlaceholderView(slotDescription: "project photo", minHeight: AppTheme.DetailHero.projectPhotoHeight, tint: AppTheme.projectsColor)
            }
            .padding(AppTheme.Spacing.xs)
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
