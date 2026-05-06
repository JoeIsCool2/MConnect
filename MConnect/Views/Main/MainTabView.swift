//
//  MainTabView.swift
//  MConnect
//

import Combine
import SwiftUI
import UIKit

struct MainTabView: View {
    let authViewModel: AuthViewModel
    @State private var selectedTab: Tab = .discover
    @State private var keyboardVisible = false

    enum Tab: Hashable, CaseIterable {
        case discover
        case connect
        case events
        case profile

        var title: String {
            switch self {
            case .discover: "Discover"
            case .connect: "Connect"
            case .events: "Events"
            case .profile: "Profile"
            }
        }

        func icon(isActive: Bool) -> String {
            switch self {
            case .discover: isActive ? "square.grid.2x2.fill" : "square.grid.2x2"
            case .connect: isActive ? "bubble.left.and.bubble.right.fill" : "bubble.left.and.bubble.right"
            case .events: isActive ? "calendar.circle.fill" : "calendar"
            case .profile: isActive ? "person.crop.circle.fill" : "person.crop.circle"
            }
        }
    }

    var body: some View {
        // Fixed VStack splits tab chrome from content — `safeAreaInset` alone often leaves NavigationStack/detail
        // content laying out behind a custom floating tab bar.
        VStack(spacing: 0) {
            ZStack {
                DiscoverTabView()
                    .opacity(selectedTab == .discover ? 1 : 0)
                    .allowsHitTesting(selectedTab == .discover)

                ConnectListView()
                    .opacity(selectedTab == .connect ? 1 : 0)
                    .allowsHitTesting(selectedTab == .connect)

                EventsListView()
                    .opacity(selectedTab == .events ? 1 : 0)
                    .allowsHitTesting(selectedTab == .events)

                ProfileView(authViewModel: authViewModel)
                    .opacity(selectedTab == .profile ? 1 : 0)
                    .allowsHitTesting(selectedTab == .profile)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !keyboardVisible {
                bottomChrome
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: keyboardVisible)
        .animation(.easeInOut(duration: 0.18), value: selectedTab)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardVisible = false
        }
        .task {
            try? await FirebaseManager.shared.syncFirestoreAuthSession()
            await LocalNotificationManager.shared.requestAuthorizationIfNeeded()
        }
    }

    private var bottomChrome: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppTheme.cardHairline)
                .frame(height: 1)

            CustomBottomTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.top, AppTheme.Spacing.sm)
                .padding(.bottom, AppTheme.Spacing.xs)
        }
        .background(Color(.systemBackground))
    }
}

private struct CustomBottomTabBar: View {
    @Binding var selectedTab: MainTabView.Tab
    @Namespace private var selectionAnimation

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ForEach(MainTabView.Tab.allCases, id: \.self) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(Color(.secondarySystemBackground), in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
        .shadow(color: AppTheme.elevatedSurfaceShadow, radius: 8, y: 2)
    }

    private func tabButton(for tab: MainTabView.Tab) -> some View {
        let isActive = selectedTab == tab

        return Button {
            if !isActive {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.spring(response: 0.28, dampingFraction: 0.82, blendDuration: 0.1)) {
                    selectedTab = tab
                }
            }
        } label: {
            VStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: tab.icon(isActive: isActive))
                    .font(.system(size: 17, weight: .semibold))
                Text(tab.title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, AppTheme.Spacing.sm)
            .padding(.vertical, AppTheme.Spacing.sm)
            .foregroundStyle(isActive ? AppTheme.brandMaroon : Color.secondary)
            .background {
                if isActive {
                    AppTheme.accentFill(AppTheme.brandMaroon, strength: .subtle)
                        .overlay(
                            Capsule()
                                .strokeBorder(AppTheme.brandMaroon.opacity(0.22), lineWidth: 1)
                        )
                        .clipShape(Capsule())
                        .matchedGeometryEffect(id: "selected_tab_background", in: selectionAnimation)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MainTabView(authViewModel: AuthViewModel())
}
