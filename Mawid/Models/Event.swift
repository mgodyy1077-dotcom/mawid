import SwiftUI

/// A date the user is counting down to (or counting up from).
struct Event: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var date: Date
    var symbol: String = Event.symbols[0]
    var colorIndex: Int = 0
    var repeatsYearly: Bool = false
    var remind: Bool = false

    static let symbols: [String] = [
        "star.fill", "gift.fill", "airplane", "graduationcap.fill",
        "heart.fill", "briefcase.fill", "birthday.cake.fill", "moon.stars.fill",
        "house.fill", "figure.run", "book.fill", "flag.checkered"
    ]

    static let palette: [Color] = [
        .blue, .indigo, .purple, .pink, .red, .orange, .green, .teal
    ]

    var color: Color {
        Event.palette[((colorIndex % Event.palette.count) + Event.palette.count) % Event.palette.count]
    }

    /// The day this event points to. For yearly events whose date has passed,
    /// this is the next anniversary (today counts as an occurrence).
    func targetDate(from now: Date = Date(), calendar: Calendar = .current) -> Date {
        let today = calendar.startOfDay(for: now)
        let base = calendar.startOfDay(for: date)
        guard repeatsYearly, base < today else { return base }
        let parts = calendar.dateComponents([.month, .day], from: base)
        return calendar.nextDate(
            after: today.addingTimeInterval(-1),
            matching: parts,
            matchingPolicy: .nextTimePreservingSmallerComponents
        ) ?? base
    }

    /// Whole days from today to the target day. Negative means the day has passed.
    func daysUntil(from now: Date = Date(), calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: now)
        return calendar.dateComponents([.day], from: today, to: targetDate(from: now, calendar: calendar)).day ?? 0
    }

    func shareText(from now: Date = Date()) -> String {
        let days = daysUntil(from: now)
        if days == 0 {
            return String(format: NSLocalizedString("share_today", comment: ""), title)
        } else if days > 0 {
            return String(format: NSLocalizedString("share_left", comment: ""), title, days)
        } else {
            return String(format: NSLocalizedString("share_ago", comment: ""), title, -days)
        }
    }
}

extension Event {
    /// Events used only when the app is launched by the screenshot UI test.
    static func screenshotSamples(now: Date = Date()) -> [Event] {
        let cal = Calendar.current
        func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: now) ?? now }
        return [
            Event(title: NSLocalizedString("seed_vacation", comment: ""), date: day(12),
                  symbol: "airplane", colorIndex: 7, remind: true),
            Event(title: NSLocalizedString("seed_wedding", comment: ""), date: day(41),
                  symbol: "heart.fill", colorIndex: 3),
            Event(title: NSLocalizedString("seed_graduation", comment: ""), date: day(118),
                  symbol: "graduationcap.fill", colorIndex: 2),
            Event(title: NSLocalizedString("seed_birthday", comment: ""),
                  date: cal.date(byAdding: .year, value: -30, to: day(203)) ?? now,
                  symbol: "birthday.cake.fill", colorIndex: 5, repeatsYearly: true),
            Event(title: NSLocalizedString("seed_running", comment: ""), date: day(-63),
                  symbol: "figure.run", colorIndex: 6)
        ]
    }
}
