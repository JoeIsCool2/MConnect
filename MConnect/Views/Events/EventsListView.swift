//
//  EventsListView.swift
//  MConnect
//

import SwiftUI

struct EventsListView: View {
    @State private var viewModel = EventsViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                Picker("Campus", selection: $viewModel.selectedCampus) {
                    Text("All campuses").tag(Optional<Campus>.none)
                    ForEach(Campus.allCases) { campus in
                        Text(campus.rawValue).tag(Optional(campus))
                    }
                }
                .pickerStyle(.menu)
                .padding(.horizontal)

                List(viewModel.events) { event in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(event.title)
                            .font(.headline)
                        Text(event.date.formatted(date: .abbreviated, time: .shortened))
                            .foregroundStyle(.secondary)
                        Text(event.campus.rawValue)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(event.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                    .listRowInsets(EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14))
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Events")
            .task {
                await viewModel.loadEvents()
            }
            .onChange(of: viewModel.selectedCampus) { _, _ in
                Task {
                    await viewModel.loadEvents()
                }
            }
            .refreshable {
                await viewModel.loadEvents()
            }
            .alert("Error", isPresented: eventsErrorBinding) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var eventsErrorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
