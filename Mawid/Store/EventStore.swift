import Foundation

/// Keeps the user's events and saves them as a JSON file on the device.
final class EventStore: ObservableObject {
    @Published private(set) var events: [Event] = []

    private let fileURL: URL?

    init(inMemory: Bool = false, seed: [Event] = []) {
        if inMemory {
            fileURL = nil
            events = seed
        } else {
            let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            fileURL = dir?.appendingPathComponent("events.json")
            load()
        }
    }

    static func makeForLaunch() -> EventStore {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-uiTestSeed") {
            return EventStore(inMemory: true, seed: Event.screenshotSamples())
        }
        if args.contains("-uiTestEmpty") {
            return EventStore(inMemory: true)
        }
        return EventStore()
    }

    // MARK: Queries

    var upcoming: [Event] {
        events.filter { $0.daysUntil() >= 0 }
            .sorted { $0.daysUntil() < $1.daysUntil() }
    }

    var past: [Event] {
        events.filter { $0.daysUntil() < 0 }
            .sorted { $0.daysUntil() > $1.daysUntil() }
    }

    func event(with id: UUID) -> Event? {
        events.first { $0.id == id }
    }

    // MARK: Changes

    func upsert(_ event: Event) {
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index] = event
        } else {
            events.append(event)
        }
        save()
    }

    func delete(ids: [UUID]) {
        events.removeAll { ids.contains($0.id) }
        NotificationManager.cancel(ids: ids)
        save()
    }

    func deleteAll() {
        NotificationManager.cancel(ids: events.map(\.id))
        events.removeAll()
        save()
    }

    /// Called when the app returns to the foreground so day counts roll over.
    func refresh() {
        objectWillChange.send()
    }

    // MARK: Persistence

    private func load() {
        guard let url = fileURL, let data = try? Data(contentsOf: url) else { return }
        events = (try? JSONDecoder().decode([Event].self, from: data)) ?? []
    }

    private func save() {
        guard let url = fileURL else { return }
        do {
            let data = try JSONEncoder().encode(events)
            try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            assertionFailure("Could not save events: \(error)")
        }
    }
}
