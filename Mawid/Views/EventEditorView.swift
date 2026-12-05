import SwiftUI
import UIKit

struct EventEditorView: View {
    /// nil when creating a new event.
    let original: Event?

    @EnvironmentObject private var store: EventStore
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var date: Date
    @State private var symbol: String
    @State private var colorIndex: Int
    @State private var repeatsYearly: Bool
    @State private var remind: Bool
    @State private var showNotificationsDenied = false
    @FocusState private var titleFocused: Bool

    init(original: Event?) {
        self.original = original
        let defaultDate = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
        _title = State(initialValue: original?.title ?? "")
        _date = State(initialValue: original?.date ?? defaultDate)
        _symbol = State(initialValue: original?.symbol ?? Event.symbols[0])
        _colorIndex = State(initialValue: original?.colorIndex ?? 0)
        _repeatsYearly = State(initialValue: original?.repeatsYearly ?? false)
        _remind = State(initialValue: original?.remind ?? false)
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private let grid = [GridItem(.adaptive(minimum: 44), spacing: 12)]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                        .focused($titleFocused)
                        .submitLabel(.done)
                        .accessibilityIdentifier("titleField")
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section {
                    Toggle("Repeats every year", isOn: $repeatsYearly)
                    Toggle("Remind me on the day", isOn: $remind)
                        .onChange(of: remind) { isOn in
                            guard isOn else { return }
                            Task {
                                let allowed = await NotificationManager.requestAuthorization()
                                if !allowed {
                                    remind = false
                                    showNotificationsDenied = true
                                }
                            }
                        }
                }

                Section("Icon") {
                    LazyVGrid(columns: grid, spacing: 12) {
                        ForEach(Event.symbols, id: \.self) { name in
                            Button {
                                symbol = name
                            } label: {
                                Image(systemName: name)
                                    .font(.title3)
                                    .frame(width: 44, height: 44)
                                    .foregroundStyle(symbol == name ? Color.white : Color.primary)
                                    .background(
                                        Circle().fill(symbol == name
                                                      ? Event.palette[colorIndex]
                                                      : Color(.tertiarySystemFill))
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text(name.replacingOccurrences(of: ".fill", with: "")))
                            .accessibilityAddTraits(symbol == name ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Color") {
                    LazyVGrid(columns: grid, spacing: 12) {
                        ForEach(Event.palette.indices, id: \.self) { index in
                            Button {
                                colorIndex = index
                            } label: {
                                Circle()
                                    .fill(Event.palette[index].gradient)
                                    .frame(width: 36, height: 36)
                                    .overlay {
                                        if colorIndex == index {
                                            Image(systemName: "checkmark")
                                                .font(.headline)
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text("Color"))
                            .accessibilityValue(Text("\(index + 1)"))
                            .accessibilityAddTraits(colorIndex == index ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(original == nil ? LocalizedStringKey("New Event") : LocalizedStringKey("Edit Event"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("cancelButton")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedTitle.isEmpty)
                        .accessibilityIdentifier("saveButton")
                }
            }
            .alert("Notifications are turned off", isPresented: $showNotificationsDenied) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("OK", role: .cancel) {}
            } message: {
                Text("To get reminders, allow notifications for Mawid in the Settings app.")
            }
            .onAppear {
                if original == nil { titleFocused = true }
            }
        }
    }

    private func save() {
        var event = original ?? Event(title: "", date: date)
        event.title = trimmedTitle
        event.date = date
        event.symbol = symbol
        event.colorIndex = colorIndex
        event.repeatsYearly = repeatsYearly
        event.remind = remind
        store.upsert(event)
        NotificationManager.schedule(event)
        dismiss()
    }
}
