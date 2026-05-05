//
//  MeetupsListView.swift
//  MConnect
//

import SwiftUI

struct MeetupsListView: View {
    @Bindable var viewModel: MeetupsViewModel

    var body: some View {
        Group {
            if viewModel.filteredMeetups.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No meetups yet",
                    message: "Plan a place and time to meet other students.",
                    systemImage: "mappin.and.ellipse"
                )
                .padding(.top, 24)
            } else {
                List(viewModel.filteredMeetups) { meetup in
                    NavigationLink {
                        MeetupDetailView(meetup: meetup)
                    } label: {
                        MeetupRowView(meetup: meetup)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14))
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGroupedBackground))
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search meetups")
        .refreshable {
            await viewModel.loadMeetups()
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
