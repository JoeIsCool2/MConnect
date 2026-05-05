//
//  ProjectsListView.swift
//  MConnect
//

import SwiftUI

struct ProjectsListView: View {
    @Bindable var viewModel: ProjectsViewModel

    var body: some View {
        Group {
            if viewModel.filteredProjects.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No projects yet",
                    message: "Share something you have completed and the tools you used.",
                    systemImage: "folder.badge.gear"
                )
                .padding(.top, 24)
            } else {
                List(viewModel.filteredProjects) { project in
                    NavigationLink {
                        ProjectDetailView(project: project)
                    } label: {
                        ProjectRowView(project: project)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14))
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGroupedBackground))
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search projects")
        .refreshable {
            await viewModel.loadProjects()
        }
        .overlay {
            if viewModel.isLoading {
                ProgressView()
            }
        }
        .alert("Error", isPresented: errorBinding) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
