//
//  MConnectAppDelegate.swift
//  MConnect
//

import FirebaseCore
import UIKit

/// Firebase swizzlers expect a UIApplicationDelegate; SwiftUI `@main` `App` does not conform by default.
final class MConnectAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        return true
    }
}
