//
//  JobsListView.swift
//  MConnect
//

import SwiftUI

struct JobsListView: View {
    @Bindable var viewModel: JobsViewModel

    var body: some View {
        Group {
            if viewModel.filteredJobs.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No jobs yet",
                    message: "Tap + in Discover to post a job listing.",
                    systemImage: "briefcase"
                )
                .padding(.top, 24)
            } else {
                List(viewModel.filteredJobs) { job in
                    NavigationLink {
                        JobDetailView(job: job)
                    } label: {
                        JobRowView(job: job)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14))
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGroupedBackground))
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search jobs")
        .refreshable {
            await viewModel.loadJobs()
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
