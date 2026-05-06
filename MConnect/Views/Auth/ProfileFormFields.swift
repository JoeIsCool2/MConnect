//
//  ProfileFormFields.swift
//  MConnect
//

import SwiftUI

struct ProfileFormFields: View {
    enum FocusField: Hashable {
        case name, skills, bio
    }

    @Binding var name: String
    @Binding var program: Program
    @Binding var skillsText: String
    @Binding var bio: String

    @FocusState private var focusedField: FocusField?

    var body: some View {
        Group {
            Section {
                labeledField(title: "Name") {
                    TextField("", text: $name)
                        .textContentType(.name)
                        .focused($focusedField, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .skills }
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
                        .focused($focusedField, equals: .skills)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .bio }
                }
                labeledField(title: "Bio") {
                    TextField("", text: $bio, axis: .vertical)
                        .focused($focusedField, equals: .bio)
                        .lineLimit(4 ... 8)
                        .submitLabel(.done)
                        .onSubmit { focusedField = nil }
                }
            } header: {
                Text("Profile")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
    }

    private func labeledField<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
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
