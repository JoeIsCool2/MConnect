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
        Section("Profile") {
            TextField("Name", text: $name)
            Picker("Program", selection: $program) {
                ForEach(Program.allCases) { p in
                    Text(p.rawValue).tag(p)
                }
            }
            TextField("Skills (comma-separated)", text: $skillsText)
            TextField("Bio", text: $bio, axis: .vertical)
                .lineLimit(3 ... 6)
        }
    }
}
