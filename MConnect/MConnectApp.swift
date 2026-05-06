//
//  MConnectApp.swift
//  MConnect
//

import SwiftUI

@main
struct MConnectApp: App {
    @UIApplicationDelegateAdaptor(MConnectAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
                .tint(AppTheme.brandMaroon)
        }
    }
}
