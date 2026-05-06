//
//  ProfileFormFields.swift
//  MConnect
//

import SwiftUI

struct ProfileFormFields: View {
    @Binding var name: String
    @Binding var program: Program
    @Binding var skillsText: String
    @Binding var bio: String

    var body: some View {
        Section {
            labeledField(title: "Name") {
                TextField("", text: $name)
                    .textContentType(.name)
            }
            VStack(alignment: .leading, spacing: AppTheme.Field.labelSpacing) {
                Text("Program")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Picker("Program", selection: $program) {
                    ForEach(Program.allCases) { p in
                        Text(p.rawValue).tag(p)
                    }
                }
                .pickerStyle(.menu)
                .tint(AppTheme.brandMaroon)
            }
            labeledField(title: "Skills (comma-separated)") {
                TextField("", text: $skillsText)
            }
            labeledField(title: "Bio") {
                TextField("", text: $bio, axis: .vertical)
                    .lineLimit(4 ... 8)
            }
        } header: {
            Text("Profile")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private func labeledField<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Field.labelSpacing) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            content()
                .padding(.horizontal, AppTheme.Field.horizontalPadding)
                .padding(.vertical, AppTheme.Field.verticalPadding)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous)
                        .strokeBorder(AppTheme.brandChromeOutline, lineWidth: 1)
                )
        }
    }
}
