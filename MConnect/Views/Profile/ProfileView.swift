//
//  ProfileView.swift
//  MConnect
//

import SwiftUI
import UIKit

struct ProfileView: View {
    let authViewModel: AuthViewModel
    @State private var viewModel = ProfileViewModel()
    @State private var showEditProfile = false

    private let brand = AppTheme.brandMaroon

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    LinearGradient(
                        colors: [AppTheme.headerWashAccent(brand), Color.clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: AppTheme.Layout.subtleHeaderGradientHeight)
                    .frame(maxWidth: .infinity)
                    .allowsHitTesting(false)

                    Group {
                        if let user = viewModel.user {
                            profileContent(user: user)
                        } else if viewModel.isLoading {
                            Color.clear.frame(height: 120)
                        } else {
                            profileUnavailablePlaceholder
                                .padding(.horizontal, AppTheme.screenPadding)
                                .padding(.top, AppTheme.Spacing.xl)
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("Edit profile") {
                            showEditProfile = true
                        }
                        Button("Sign out", role: .destructive) {
                            authViewModel.signOut()
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .font(.body.weight(.medium))
                    }
                    .accessibilityLabel("Profile actions")
                    .disabled(viewModel.user == nil && !viewModel.isLoading)
                }
            }
            .sheet(isPresented: $showEditProfile, onDismiss: {
                Task {
                    await viewModel.load()
                }
            }) {
                ProfileEditView(authViewModel: authViewModel)
            }
            .task {
                await viewModel.load()
            }
            .refreshable {
                await viewModel.load()
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView()
                }
            }
            .alert("Error", isPresented: profileErrorBinding) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    @ViewBuilder
    private func profileContent(user: AppUser) -> some View {
        VStack(spacing: AppTheme.Layout.sectionGap) {
            profileHero(user: user)

            ProfileActivitySummaryCard(
                jobCount: viewModel.myJobs.count,
                projectCount: viewModel.myProjects.count,
                teammateCount: viewModel.myTeammates.count,
                meetupCount: viewModel.myMeetups.count
            )

            ProfileAboutCard(user: user)

            ProfileRailSection(
                title: "Openings I shared",
                eyebrow: "Shared jobs",
                segment: .jobs,
                items: viewModel.myJobs.map { ProfileRailItem(id: $0.id, title: $0.title, subtitle: $0.company) },
                destination: { item in
                    if let match = viewModel.myJobs.first(where: { $0.id == item.id }) {
                        AnyView(JobDetailView(job: match))
                    } else {
                        AnyView(EmptyView())
                    }
                }
            )

            ProfileRailSection(
                title: "My completed projects",
                eyebrow: "Showcase",
                segment: .projects,
                items: viewModel.myProjects.map { ProfileRailItem(id: $0.id, title: $0.title, subtitle: $0.programTag.rawValue) },
                destination: { item in
                    if let match = viewModel.myProjects.first(where: { $0.id == item.id }) {
                        AnyView(ProjectDetailView(project: match))
                    } else {
                        AnyView(EmptyView())
                    }
                }
            )

            ProfileRailSection(
                title: "My teammate requests",
                eyebrow: "Collab",
                segment: .teammates,
                items: viewModel.myTeammates.map {
                    ProfileRailItem(
                        id: $0.id,
                        title: $0.title,
                        subtitle: Array($0.neededSkills.prefix(2)).joined(separator: ", ")
                    )
                },
                destination: { item in
                    if let match = viewModel.myTeammates.first(where: { $0.id == item.id }) {
                        AnyView(TeammateDetailView(request: match))
                    } else {
                        AnyView(EmptyView())
                    }
                }
            )

            ProfileRailSection(
                title: "My meetups",
                eyebrow: "Hangouts",
                segment: .meetups,
                items: viewModel.myMeetups.map {
                    ProfileRailItem(
                        id: $0.id,
                        title: $0.title,
                        subtitle: $0.date.formatted(date: .abbreviated, time: .shortened)
                    )
                },
                destination: { item in
                    if let match = viewModel.myMeetups.first(where: { $0.id == item.id }) {
                        AnyView(MeetupDetailView(meetup: match))
                    } else {
                        AnyView(EmptyView())
                    }
                }
            )

            ProfileDemoResetCard()
        }
        .padding(.top, AppTheme.Spacing.xs)
        .padding(.bottom, AppTheme.Layout.scrollBottomInset)
    }

    private var profileUnavailablePlaceholder: some View {
        ContentUnavailableView {
            Label("Profile unavailable", systemImage: "person.crop.circle.badge.questionmark")
        } description: {
            Text("Sign in again or pull to refresh.")
        }
    }

    private func profileHero(user: AppUser) -> some View {
        let stripHeight: CGFloat = 120

        return VStack(spacing: 0) {
            Group {
                if let art = UIImage(named: "profile_cover_banner") {
                    Image(uiImage: art)
                        .resizable()
                        .scaledToFill()
                } else {
                    DesignerPlaceholderView(
                        slotDescription: "profile cover banner art",
                        minHeight: 110,
                        tint: AppTheme.brandWhite.opacity(0.85)
                    )
                }
            }
            .frame(maxWidth: .infinity, minHeight: 110, maxHeight: 130)
            .clipped()

            ZStack(alignment: .topLeading) {
                AppTheme.brandHeroGradient
                    .frame(height: stripHeight)

                HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
                    InitialsAvatarView(name: user.name, size: 82, borderColor: AppTheme.brandWhite)
                        .offset(y: -46)
                        .shadow(color: AppTheme.compactLiftShadow, radius: 8, y: 4)

                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        Text(user.name)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppTheme.brandWhite)
                            .lineLimit(2)
                            .minimumScaleFactor(0.85)

                        Label(user.program.rawValue, systemImage: "graduationcap.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.brandWhite.opacity(0.95))
                            .labelStyle(.titleAndIcon)
                            .lineLimit(2)

                        Label(user.email, systemImage: "envelope.fill")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(AppTheme.brandWhite.opacity(0.88))
                            .labelStyle(.titleAndIcon)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.top, AppTheme.Spacing.sm)
                .padding(.bottom, AppTheme.Spacing.lg)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .strokeBorder(AppTheme.brandWhite.opacity(0.28), lineWidth: 1)
        )
        .shadow(color: AppTheme.elevatedSurfaceShadow, radius: 16, y: 8)
        .padding(.horizontal, AppTheme.screenPadding)
    }

    private var profileErrorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

// MARK: - Activity summary

private struct ProfileActivitySummaryCard: View {
    let jobCount: Int
    let projectCount: Int
    let teammateCount: Int
    let meetupCount: Int

    private let brand = AppTheme.brandMaroon

    private var total: Int {
        jobCount + projectCount + teammateCount + meetupCount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(brand)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your footprint")
                        .font(.subheadline.weight(.semibold))
                    Text(total == 0 ? "Post something in Discover to fill these rails." : "\(total) posts across campus categories.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 0) {
                statCell(count: jobCount, label: "Shared", tint: AppTheme.jobsColor)
                divider
                statCell(count: projectCount, label: "Projects", tint: AppTheme.projectsColor)
                divider
                statCell(count: teammateCount, label: "Team", tint: AppTheme.teammatesColor)
                divider
                statCell(count: meetupCount, label: "Meetups", tint: AppTheme.meetupsColor)
            }
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(AppTheme.accentFill(brand, strength: .whisper), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        }
        .padding(AppTheme.Spacing.lg)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
        .padding(.horizontal, AppTheme.screenPadding)
    }

    private var divider: some View {
        Rectangle()
            .fill(AppTheme.softStructuralDivider)
            .frame(width: 1)
            .padding(.vertical, AppTheme.Spacing.xs)
    }

    private func statCell(count: Int, label: String, tint: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(tint)
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - About

private struct ProfileAboutCard: View {
    let user: AppUser

    private let brand = AppTheme.brandMaroon

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeaderLarge(eyebrow: "About you", title: "Bio & skills", eyebrowTint: brand)

            Text(user.bio.isEmpty ? "Tell others what you're working on — tap Edit in the menu above." : user.bio)
                .font(.body)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            if !user.skills.isEmpty {
                Divider()
                    .padding(.vertical, AppTheme.Spacing.xs)

                Text("SKILLS")
                    .font(AppTheme.eyebrow)
                    .foregroundStyle(brand)

                FlowSkillsRow(skills: user.skills)
            }
        }
        .padding(AppTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
        .padding(.horizontal, AppTheme.screenPadding)
    }
}

// MARK: - Demo reset

private struct ProfileDemoResetCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Label("Demo workspace", systemImage: "sparkles")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.brandMaroon)

            Button(role: .destructive) {
                FirebaseManager.shared.resetDemoData()
            } label: {
                Text("Reset demo data")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Text("Clears local demo data and signs you out.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(AppTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
        .padding(.horizontal, AppTheme.screenPadding)
    }
}

private struct ProfileRailItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
}

private struct ProfileRailSection: View {
    let title: String
    let eyebrow: String
    let segment: DiscoverSegment
    let items: [ProfileRailItem]
    let destination: (ProfileRailItem) -> AnyView

    private var accent: Color {
        CategoryStyle.color(for: segment)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeaderLarge(eyebrow: eyebrow, title: title, eyebrowTint: accent)
                .padding(.horizontal, AppTheme.screenPadding)

            if items.isEmpty {
                DesignerPlaceholderView(
                    slotDescription: "\(title.lowercased()) rail empty state",
                    minHeight: 100,
                    tint: accent
                )
                .padding(.horizontal, AppTheme.screenPadding)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        ForEach(items) { item in
                            NavigationLink {
                                destination(item)
                            } label: {
                                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                                    Image(systemName: CategoryStyle.systemImage(for: segment))
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(accent)

                                    Text(item.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                        .lineLimit(2)
                                        .minimumScaleFactor(0.9)

                                    Text(item.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)

                                    Spacer(minLength: 0)

                                    HStack {
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .padding(AppTheme.Spacing.lg)
                                .frame(width: 228, height: 138, alignment: .leading)
                                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                                        .strokeBorder(AppTheme.railCardOutline(accent), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, AppTheme.screenPadding)
                    .padding(.vertical, AppTheme.Spacing.xs)
                }
            }
        }
    }
}

private struct FlowSkillsRow: View {
    let skills: [String]

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 112), spacing: AppTheme.Spacing.sm)],
            alignment: .leading,
            spacing: AppTheme.Spacing.sm
        ) {
            ForEach(skills, id: \.self) { skill in
                Text(skill)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppTheme.accentFill(AppTheme.brandMaroon, strength: .subtle), in: Capsule())
                    .foregroundStyle(AppTheme.brandMaroon)
            }
        }
    }
}
