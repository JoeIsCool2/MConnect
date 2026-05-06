//
//  SectionHeaderLarge.swift
//  MConnect
//

import SwiftUI

struct SectionHeaderLarge: View {
    let eyebrow: String
    let title: String
    var eyebrowTint: Color = AppTheme.brandMaroon

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Layout.headerEyebrowToTitle) {
            Text(eyebrow.uppercased())
                .font(AppTheme.eyebrow)
                .foregroundStyle(eyebrowTint)
            Text(title)
                .font(AppTheme.sectionTitle)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, AppTheme.Layout.headerToContent)
    }
}
