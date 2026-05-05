//
//  DemoModeBanner.swift
//  MConnect
//

import SwiftUI

struct DemoModeBanner: View {
    @AppStorage("demoModeBannerDismissed") private var dismissed = false

    var body: some View {
        if !dismissed {
            HStack {
                Image(systemName: "ladybug.fill")
                Text("Demo Mode — data stays on this device.")
                    .font(.caption.weight(.medium))
                Spacer(minLength: 8)
                Button("Dismiss") {
                    dismissed = true
                }
                .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.orange.opacity(0.18), in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
            .padding(.top, 6)
        }
    }
}
