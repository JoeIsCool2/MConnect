//
//  LocalNotificationManager.swift
//  MConnect
//

import Foundation
import UserNotifications

actor LocalNotificationManager {
    static let shared = LocalNotificationManager()

    private var didRequestPermission = false

    func requestAuthorizationIfNeeded() async {
        guard !didRequestPermission else { return }
        didRequestPermission = true
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            // Notifications are optional in demo mode.
        }
    }

    func notify(title: String, body: String, idPrefix: String) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "\(idPrefix)-\(UUID().uuidString)", content: content, trigger: trigger)
        do {
            try await center.add(request)
        } catch {
            // Silent fail in demo mode.
        }
    }
}
