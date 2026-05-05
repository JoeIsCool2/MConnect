//
//  MainTabView.swift
//  MConnect
//

import SwiftUI

struct MainTabView: View {
    let authViewModel: AuthViewModel

    var body: some View {
        VStack(spacing: 0) {
            DemoModeBanner()
            TabView {
                DiscoverTabView()
                    .tabItem {
                        Label("Discover", systemImage: "square.grid.2x2")
                    }
                EventsListView()
                    .tabItem {
                        Label("Events", systemImage: "calendar")
                    }
                ProfileView(authViewModel: authViewModel)
                    .tabItem {
                        Label("Profile", systemImage: "person.crop.circle")
                    }
            }
        }
    }
}

#Preview {
    MainTabView(authViewModel: AuthViewModel())
}
