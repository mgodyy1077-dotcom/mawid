import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: EventStore
    @State private var showingEditor = false
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if store.events.isEmpty {
                    EmptyStateView { showingEditor = true }
                } else {
                    eventList
                }
            }
            .navigationTitle("Mawid")
            .navigationDestination(for: UUID.self) { id in
                EventDetailView(eventID: id)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel(Text("Settings"))
                    .accessibilityIdentifier("settingsButton")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(Text("Add Event"))
                    .accessibilityIdentifier("addButton")
                }
            }
            .sheet(isPresented: $showingEditor) {
                EventEditorView(original: nil)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }

    private var eventList: some View {
        let upcoming = store.upcoming
        let past = store.past
        return List {
            if !upcoming.isEmpty {
                Section("Upcoming") {
                    ForEach(upcoming) { event in
                        NavigationLink(value: event.id) { EventRow(event: event) }
                            .accessibilityIdentifier("eventRow")
                    }
                    .onDelete { offsets in
                        store.delete(ids: offsets.map { upcoming[$0].id })
                    }
                }
            }
            if !past.isEmpty {
                Section("Past") {
                    ForEach(past) { event in
                        NavigationLink(value: event.id) { EventRow(event: event) }
                            .accessibilityIdentifier("eventRow")
                    }
                    .onDelete { offsets in
                        store.delete(ids: offsets.map { past[$0].id })
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

struct EmptyStateView: View {
    var onAdd: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 64, weight: .regular))
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text("No events yet")
                .font(.title2.bold())
            Text("Add a date you're looking forward to, or one you want to remember.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: onAdd) {
                Label("Add Event", systemImage: "plus")
                    .padding(.horizontal, 8)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("emptyAddButton")
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EventRow: View {
    let event: Event

    var body: some View {
        let days = event.daysUntil()
        HStack(spacing: 14) {
            EventBadge(event: event, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(event.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(event.targetDate().formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            DayCount(days: days, compact: true)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

struct EventBadge: View {
    let event: Event
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(event.color.gradient)
            Image(systemName: event.symbol)
                .font(.system(size: size * 0.45, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// The big number with "days left / days ago / Today" under it.
struct DayCount: View {
    let days: Int
    var compact: Bool = false

    var body: some View {
        VStack(alignment: compact ? .trailing : .center, spacing: 0) {
            if days == 0 {
                Text("Today")
                    .font(compact ? Font.headline : Font.largeTitle.bold())
                    .foregroundStyle(Color.accentColor)
            } else {
                Text(abs(days), format: .number)
                    .font(.system(size: compact ? 26 : 88, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text(days > 0 ? LocalizedStringKey("days left") : LocalizedStringKey("days ago"))
                    .font(compact ? Font.caption : Font.title3)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
