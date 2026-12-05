import XCTest
@testable import Mawid

final class EventTests: XCTestCase {
    private var calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    func testFutureEventCountsDaysLeft() {
        let event = Event(title: "Trip", date: date(2026, 12, 25))
        XCTAssertEqual(event.daysUntil(from: date(2026, 12, 5), calendar: calendar), 20)
    }

    func testSameDayIsZeroRegardlessOfTime() {
        let event = Event(title: "Today", date: date(2026, 12, 5, 23))
        XCTAssertEqual(event.daysUntil(from: date(2026, 12, 5, 1), calendar: calendar), 0)
    }

    func testPastEventIsNegative() {
        let event = Event(title: "Past", date: date(2026, 11, 30))
        XCTAssertEqual(event.daysUntil(from: date(2026, 12, 5), calendar: calendar), -5)
    }

    func testYearlyEventRollsToNextAnniversary() {
        let event = Event(title: "Birthday", date: date(1990, 3, 10), repeatsYearly: true)
        let target = event.targetDate(from: date(2026, 12, 5), calendar: calendar)
        let parts = calendar.dateComponents([.year, .month, .day], from: target)
        XCTAssertEqual(parts.year, 2027)
        XCTAssertEqual(parts.month, 3)
        XCTAssertEqual(parts.day, 10)
        XCTAssertEqual(event.daysUntil(from: date(2026, 12, 5), calendar: calendar), 95)
    }

    func testYearlyEventOnItsDayIsToday() {
        let event = Event(title: "Birthday", date: date(1990, 12, 5), repeatsYearly: true)
        XCTAssertEqual(event.daysUntil(from: date(2026, 12, 5, 20), calendar: calendar), 0)
    }

    func testYearlyEventLaterThisYear() {
        let event = Event(title: "Anniversary", date: date(2015, 12, 20), repeatsYearly: true)
        XCTAssertEqual(event.daysUntil(from: date(2026, 12, 5), calendar: calendar), 15)
    }

    func testLeapDayYearlyEventStillResolves() {
        let event = Event(title: "Leap", date: date(2024, 2, 29), repeatsYearly: true)
        let days = event.daysUntil(from: date(2026, 12, 5), calendar: calendar)
        XCTAssertGreaterThan(days, 0)
        XCTAssertLessThan(days, 460) // Feb 29 resolves to the nearest valid day
    }

    func testColorIndexNeverCrashes() {
        XCTAssertNotNil(Event(title: "A", date: Date(), colorIndex: 99).color)
        XCTAssertNotNil(Event(title: "B", date: Date(), colorIndex: -3).color)
    }

    func testEventRoundTripsThroughJSON() throws {
        let event = Event(title: "Exam", date: date(2027, 1, 15), symbol: "book.fill",
                          colorIndex: 2, repeatsYearly: false, remind: true)
        let data = try JSONEncoder().encode([event])
        let decoded = try JSONDecoder().decode([Event].self, from: data)
        XCTAssertEqual(decoded, [event])
    }

    func testStoreUpsertAndDelete() {
        let store = EventStore(inMemory: true)
        var event = Event(title: "One", date: Date())
        store.upsert(event)
        XCTAssertEqual(store.events.count, 1)
        event.title = "Renamed"
        store.upsert(event)
        XCTAssertEqual(store.events.count, 1)
        XCTAssertEqual(store.event(with: event.id)?.title, "Renamed")
        store.delete(ids: [event.id])
        XCTAssertTrue(store.events.isEmpty)
    }

    func testStoreSplitsUpcomingAndPast() {
        let now = Date()
        let soon = Event(title: "Soon", date: now.addingTimeInterval(86_400 * 3))
        let later = Event(title: "Later", date: now.addingTimeInterval(86_400 * 30))
        let gone = Event(title: "Gone", date: now.addingTimeInterval(-86_400 * 10))
        let store = EventStore(inMemory: true, seed: [later, gone, soon])
        XCTAssertEqual(store.upcoming.map(\.title), ["Soon", "Later"])
        XCTAssertEqual(store.past.map(\.title), ["Gone"])
    }
}
