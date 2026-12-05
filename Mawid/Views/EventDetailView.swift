import SwiftUI

struct EventDetailView: View {
    let eventID: UUID

    @EnvironmentObject private var store: EventStore
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditor = false
    @State private var confirmingDelete = false

    var body: some View {
        if let event = store.event(with: eventID) {
            content(for: event)
        } else {
            Color.clear
        }
    }

    private func content(for event: Event) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                EventBadge(event: event, size: 96)
                    .padding(.top, 24)

                Text(event.title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)

                VStack(spacing: 4) {
                    Text(event.targetDate().formatted(date: .complete, time: .omitted))
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    if event.repeatsYearly {
                        Label("Every year", systemImage: "arrow.triangle.2.circlepath")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    if event.remind {
                        Label("Reminder on", systemImage: "bell.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                DayCount(days: event.daysUntil())
                    .padding(.vertical, 8)

                TimelineView(.periodic(from: Date(), by: 1)) { context in
                    CountdownBreakdown(target: event.targetDate(from: context.date), now: context.date)
                }

                Button(role: .destructive) {
                    confirmingDelete = true
                } label: {
                    Label("Delete Event", systemImage: "trash")
                }
                .buttonStyle(.bordered)
                .padding(.top, 16)
                .accessibilityIdentifier("deleteButton")
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .background(event.color.opacity(0.08).ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                ShareLink(item: event.shareText())
                    .accessibilityIdentifier("shareButton")
                Button("Edit") {
                    showingEditor = true
                }
                .accessibilityIdentifier("editButton")
            }
        }
        .sheet(isPresented: $showingEditor) {
            EventEditorView(original: event)
        }
        .confirmationDialog("Delete Event", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                store.delete(ids: [event.id])
                dismiss()
            }
        } message: {
            Text("This event will be permanently deleted.")
        }
    }
}

/// Live days / hours / minutes / seconds until the target day starts.
struct CountdownBreakdown: View {
    let target: Date
    let now: Date

    var body: some View {
        if target > now {
            let parts = Calendar.current.dateComponents([.day, .hour, .minute, .second], from: now, to: target)
            VStack(spacing: 8) {
                Text("Until the day begins")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    unit(parts.day ?? 0, "Days")
                    unit(parts.hour ?? 0, "Hours")
                    unit(parts.minute ?? 0, "Minutes")
                    unit(parts.second ?? 0, "Seconds")
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func unit(_ value: Int, _ label: LocalizedStringKey) -> some View {
        VStack(spacing: 4) {
            Text(value, format: .number)
                .font(.system(.title2, design: .rounded).bold())
                .monospacedDigit()
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
