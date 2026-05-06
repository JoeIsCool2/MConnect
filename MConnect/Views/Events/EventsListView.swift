//
//  EventsListView.swift
//  MConnect
//

import SwiftUI

struct EventsListView: View {
    @State private var viewModel = EventsViewModel()

    private let brand = AppTheme.brandMaroon

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ZStack(alignment: .top) {
                        LinearGradient(
                            colors: [AppTheme.headerWashAccent(brand), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: AppTheme.Layout.eventsHeaderGradientHeight)
                        .frame(maxWidth: .infinity)
                        .allowsHitTesting(false)

                        VStack(spacing: AppTheme.Layout.headerClusterSpacing) {
                            EventsHeroStrip(
                                eventCount: viewModel.displayedEvents.count,
                                thisWeekCount: eventsStartingWithinDays(viewModel.displayedEvents, days: 7)
                            )

                            CampusFilterBar(selection: $viewModel.selectedCampus)
                        }
                        .padding(.top, AppTheme.Spacing.xs)
                        .padding(.bottom, AppTheme.Layout.headerToContent)
                    }

                    if viewModel.displayedEvents.isEmpty && !viewModel.isLoading {
                        EmptyStateView(
                            title: viewModel.events.isEmpty ? "No events" : "No matches",
                            message: viewModel.events.isEmpty
                                ? "Check back soon—new workshops and gatherings open to all students get posted here."
                                : "Try another search or campus filter.",
                            systemImage: "calendar",
                            accentTint: brand
                        )
                        .padding(.top, AppTheme.Spacing.lg)
                    } else {
                        LazyVStack(spacing: AppTheme.Layout.sectionGap) {
                            EventsComingUpCarousel(events: comingUpEvents(viewModel.displayedEvents))

                            ForEach(Array(eventSections(viewModel.displayedEvents).enumerated()), id: \.offset) { _, section in
                                sectionView(title: section.title, events: section.events)
                            }
                        }
                        .padding(.top, AppTheme.Layout.feedTopInset)
                        .padding(.bottom, AppTheme.Layout.scrollBottomInset)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Events")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .searchable(text: $viewModel.searchText, prompt: "Search campus events")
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
            .overlay {
                if viewModel.isLoading {
                    ProgressView()
                }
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

    /// Events from today through the next `days` days (inclusive window by calendar day).
    private func eventsStartingWithinDays(_ events: [Event], days: Int) -> Int {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        guard let end = cal.date(byAdding: .day, value: days, to: start) else { return 0 }
        return events.filter { $0.date >= start && $0.date < end }.count
    }

    private func comingUpEvents(_ events: [Event]) -> [Event] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        guard let horizon = cal.date(byAdding: .day, value: 14, to: start) else { return [] }
        return events
            .filter { $0.date >= start && $0.date <= horizon }
            .sorted { $0.date < $1.date }
            .prefix(10)
            .map { $0 }
    }

    private func eventSections(_ events: [Event]) -> [(title: String, events: [Event])] {
        EventsScheduleBuckets.sections(events)
    }

    @ViewBuilder
    private func sectionView(title: String, events: [Event]) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
            Text(title)
                .font(.caption.weight(.semibold).smallCaps())
                .foregroundStyle(.secondary)
                .padding(.horizontal, AppTheme.screenPadding)

            LazyVStack(spacing: AppTheme.Spacing.md) {
                ForEach(events) { event in
                    NavigationLink {
                        EventDetailView(event: event)
                    } label: {
                        EventRowCard(event: event)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }
}

// MARK: - Hero

private struct EventsHeroStrip: View {
    let eventCount: Int
    let thisWeekCount: Int

    private let brand = AppTheme.brandMaroon

    var body: some View {
        HStack(alignment: .center, spacing: AppTheme.Spacing.md) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(brand)
                .frame(width: 56, height: 56)
                .background(AppTheme.accentFill(brand, strength: .subtle), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text("ALL-STUDENT EVENTS")
                    .font(AppTheme.eyebrow)
                    .foregroundStyle(brand)
                Text("\(eventCount) event\(eventCount == 1 ? "" : "s")")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
                Text("Any program can attend—campus-wide workshops, fairs, and meetups.")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if thisWeekCount > 0 {
                    Text("\(thisWeekCount) in the next 7 days")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.vertical, AppTheme.Spacing.md)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
        .padding(.horizontal, AppTheme.screenPadding)
    }
}

// MARK: - Campus chips

private struct CampusFilterBar: View {
    @Binding var selection: Campus?

    private let brand = AppTheme.brandMaroon

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                campusChip(nil, label: "All")
                ForEach(Campus.allCases) { campus in
                    campusChip(campus, label: campus.rawValue)
                }
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }

    private func campusChip(_ campus: Campus?, label: String) -> some View {
        let selected = selection == campus
        return Button {
            selection = campus
        } label: {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.sm)
                .foregroundStyle(selected ? brand : Color.secondary)
                .background(
                    selected ? AppTheme.accentFill(brand, strength: .subtle) : Color(.secondarySystemBackground),
                    in: Capsule()
                )
                .overlay(
                    Capsule()
                        .strokeBorder(selected ? brand.opacity(0.35) : AppTheme.cardHairline, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Coming up carousel

private struct EventsComingUpCarousel: View {
    let events: [Event]

    private let brand = AppTheme.brandMaroon

    var body: some View {
        if events.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
                VStack(alignment: .leading, spacing: AppTheme.Layout.headerEyebrowToTitle) {
                    Text("COMING UP")
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(brand)
                    Text("Next two weeks")
                        .font(AppTheme.sectionTitle)
                        .foregroundStyle(.primary)
                    Text("Open to every program")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        ForEach(events) { event in
                            NavigationLink {
                                EventDetailView(event: event)
                            } label: {
                                EventComingUpCard(event: event)
                            }
                            .buttonStyle(.plain)
                            .frame(width: 260)
                        }
                    }
                    .padding(.leading, AppTheme.screenPadding)
                    .padding(.trailing, AppTheme.screenPadding)
                }
                .padding(.horizontal, -AppTheme.screenPadding)
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }
}

private struct EventComingUpCard: View {
    let event: Event

    private let brand = AppTheme.brandMaroon

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(event.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                .font(.caption.weight(.bold))
                .foregroundStyle(brand)
            Text(event.title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
            Text(event.date.formatted(date: .omitted, time: .shortened))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(event.campus.rawValue)
                .font(.caption.weight(.semibold))
                .foregroundStyle(brand)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(AppTheme.accentFill(brand, strength: .subtle), in: Capsule())
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}

// MARK: - Schedule buckets

private enum EventsScheduleBuckets {
    static func sections(_ events: [Event]) -> [(title: String, events: [Event])] {
        let cal = Calendar.current
        let now = Date()
        guard let startToday = cal.date(from: cal.dateComponents([.year, .month, .day], from: now)),
              let tomorrowStart = cal.date(byAdding: .day, value: 1, to: startToday)
        else {
            return events.isEmpty ? [] : [("All events", events.sorted { $0.date < $1.date })]
        }

        var today: [Event] = []
        var tomorrow: [Event] = []
        var thisWeek: [Event] = []
        var later: [Event] = []
        var past: [Event] = []

        let sorted = events.sorted { $0.date < $1.date }

        for event in sorted {
            let eventDay = cal.startOfDay(for: event.date)
            if eventDay < startToday {
                past.append(event)
                continue
            }
            if cal.isDate(event.date, inSameDayAs: now) {
                today.append(event)
                continue
            }
            if cal.isDate(event.date, inSameDayAs: tomorrowStart) {
                tomorrow.append(event)
                continue
            }
            let sameWeek = cal.isDate(event.date, equalTo: now, toGranularity: .weekOfYear)
                && cal.component(.yearForWeekOfYear, from: event.date) == cal.component(.yearForWeekOfYear, from: now)
            if sameWeek {
                thisWeek.append(event)
            } else if event.date >= startToday {
                later.append(event)
            }
        }

        var result: [(title: String, events: [Event])] = []
        if !today.isEmpty { result.append(("Today", today)) }
        if !tomorrow.isEmpty { result.append(("Tomorrow", tomorrow)) }
        if !thisWeek.isEmpty { result.append(("Rest of this week", thisWeek)) }
        if !later.isEmpty { result.append(("Later", later)) }
        if !past.isEmpty { result.append(("Past", past)) }
        return result
    }
}

// MARK: - Row card

private struct EventRowCard: View {
    let event: Event

    private let brand = AppTheme.brandMaroon

    var body: some View {
        let cal = Calendar.current
        let month = event.date.formatted(.dateTime.month(.abbreviated))
        let day = String(cal.component(.day, from: event.date))
        let weekday = event.date.formatted(.dateTime.weekday(.wide))

        HStack(alignment: .top, spacing: AppTheme.Spacing.lg) {
            VStack(spacing: AppTheme.Spacing.xs) {
                Text(weekday)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(month.uppercased())
                    .font(.caption2.weight(.heavy))
                    .foregroundStyle(brand)
                Text(day)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(brand)
                    .monospacedDigit()
            }
            .frame(width: 72)
            .padding(.vertical, AppTheme.Spacing.md)
            .padding(.horizontal, AppTheme.Spacing.sm)
            .background(
                LinearGradient(
                    colors: [
                        AppTheme.accentFill(brand, strength: .standard),
                        AppTheme.accentFill(brand, strength: .subtle)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .strokeBorder(brand.opacity(0.2), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text(event.title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(3)
                    .minimumScaleFactor(0.92)
                    .fixedSize(horizontal: false, vertical: true)

                WrappingHStack(horizontalSpacing: AppTheme.Spacing.sm, verticalSpacing: AppTheme.Spacing.sm) {
                    MetadataPill(
                        text: event.date.formatted(date: .abbreviated, time: .shortened),
                        systemImage: "clock.fill",
                        tint: brand
                    )
                    Text(event.campus.rawValue)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(brand)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(AppTheme.accentFill(brand, strength: .subtle), in: Capsule())
                }

                Text(event.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(AppTheme.Spacing.lg)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}
