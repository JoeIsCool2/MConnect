//
//  TeammatesListView.swift
//  MConnect
//

import SwiftUI

struct TeammatesListView: View {
    @Bindable var viewModel: TeammatesViewModel

    var body: some View {
        Group {
            if viewModel.filteredRequests.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No teammate requests",
                    message: "Post what roles or skills you need for a project.",
                    systemImage: "person.3.sequence"
                )
                .padding(.top, 24)
            } else {
                List(viewModel.filteredRequests) { request in
                    NavigationLink {
                        TeammateDetailView(request: request)
                    } label: {
                        TeammateRowView(request: request)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14))
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGroupedBackground))
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search requests")
        .refreshable {
            await viewModel.loadRequests()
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
