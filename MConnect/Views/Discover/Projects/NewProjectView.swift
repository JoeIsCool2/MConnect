//
//  NewProjectView.swift
//  MConnect
//

import PhotosUI
import SwiftUI
import UIKit

struct NewProjectView: View {
    @Bindable var viewModel: ProjectsViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var descriptionText = ""
    @State private var toolsText = ""
    @State private var programTag: Program = .iosAppDevelopment
    @State private var projectURL = ""
    @State private var pickedItem: PhotosPickerItem?
    @State private var image: UIImage?

    private enum Field: Hashable {
        case title, tools, description, url
    }

    @FocusState private var focusedField: Field?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ComposeHeaderStrip(
                    segment: .projects,
                    title: "New completed project",
                    subtitle: "Highlight tools, screenshots, or links."
                )
                Form {
                    Section("Project") {
                        TextField("Title", text: $title)
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .tools }
                        Picker("Program tag", selection: $programTag) {
                            ForEach(Program.allCases) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                        TextField("Tools (comma-separated)", text: $toolsText)
                            .focused($focusedField, equals: .tools)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .description }
                        TextField("Description", text: $descriptionText, axis: .vertical)
                            .focused($focusedField, equals: .description)
                            .lineLimit(4 ... 10)
                        TextField("Project link (optional)", text: $projectURL)
                            .focused($focusedField, equals: .url)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.URL)
                            .submitLabel(.done)
                            .onSubmit { focusedField = nil }
                    }
                    Section {
                        PhotosPicker(selection: $pickedItem, matching: .images) {
                            Label("Screenshot / photo (optional)", systemImage: "photo.on.rectangle")
                        }
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 180)
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("New project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        let tools = toolsText
                            .split(separator: ",")
                            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                            .filter { !$0.isEmpty }
                        Task {
                            await viewModel.createProject(
                                title: title,
                                description: descriptionText,
                                toolsUsed: tools,
                                programTag: programTag,
                                projectURL: projectURL,
                                image: image
                            )
                            if viewModel.errorMessage == nil {
                                dismiss()
                            }
                        }
                    }
                    .disabled(!canPost)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            .onChange(of: pickedItem) { _, newItem in
                Task { await loadImage(from: newItem) }
            }
            .alert("Error", isPresented: errorBinding) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var canPost: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !toolsText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }

    private func loadImage(from item: PhotosPickerItem?) async {
        guard let item else {
            await MainActor.run { image = nil }
            return
        }
        if let data = try? await item.loadTransferable(type: Data.self),
           let ui = UIImage(data: data) {
            await MainActor.run { image = ui }
        }
    }
}
