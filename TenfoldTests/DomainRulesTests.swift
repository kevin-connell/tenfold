import Foundation
import XCTest
@testable import Tenfold

final class DomainRulesTests: XCTestCase {
    func testRevisionMadeTodayChangesTodayAndTomorrowButNotYesterday() {
        let habitId = UUID()
        let yesterday = date(2026, 9, 12)
        let today = date(2026, 9, 13)
        let tomorrow = date(2026, 9, 14)
        let revisions = [
            HabitRevision(
                habitId: habitId,
                name: "Make Art",
                pointValue: 3,
                effectiveFrom: yesterday
            ),
            HabitRevision(
                habitId: habitId,
                name: "Make Art",
                pointValue: 5,
                effectiveFrom: today
            )
        ]

        XCTAssertEqual(points(on: yesterday, habitId: habitId, revisions: revisions), 3)
        XCTAssertEqual(points(on: today, habitId: habitId, revisions: revisions), 5)
        XCTAssertEqual(points(on: tomorrow, habitId: habitId, revisions: revisions), 5)
    }

    func testIntentionAndCompletionRemainIndependent() {
        let record = DailyHabitRecord(
            dayEntryId: UUID(),
            habitId: UUID(),
            intendedAt: date(2026, 9, 13)
        )

        XCTAssertTrue(record.isIntended)
        XCTAssertFalse(record.isCompleted)

        record.completedAt = date(2026, 9, 13, hour: 20)
        XCTAssertTrue(record.isIntended)
        XCTAssertTrue(record.isCompleted)

        record.completedAt = nil
        XCTAssertTrue(record.isIntended)
        XCTAssertFalse(record.isCompleted)
    }

    func testArchivedHabitRemainsAvailableBeforeItsArchiveDay() {
        let habit = Habit(
            name: "See Friends",
            createdAt: date(2026, 9, 1),
            archivedAt: date(2026, 9, 13)
        )

        XCTAssertTrue(habit.wasAvailable(on: date(2026, 9, 12)))
        XCTAssertFalse(habit.wasAvailable(on: date(2026, 9, 13)))
        XCTAssertFalse(habit.wasAvailable(on: date(2026, 9, 14)))
    }

    func testWeeklyAverageCountsDaysWithoutEntriesAsZero() {
        let habitId = UUID()
        let firstDay = date(2026, 9, 7)
        let finalDay = date(2026, 9, 13)
        let firstEntry = DayEntry(date: firstDay)
        let finalEntry = DayEntry(date: finalDay)
        let records = [
            DailyHabitRecord(
                dayEntryId: firstEntry.id,
                habitId: habitId,
                completedAt: firstDay
            ),
            DailyHabitRecord(
                dayEntryId: finalEntry.id,
                habitId: habitId,
                completedAt: finalDay
            )
        ]
        let revision = HabitRevision(
            habitId: habitId,
            name: "Make Art",
            pointValue: 7,
            effectiveFrom: firstDay
        )

        let average = StatsEngine.weeklyAverage(
            dayEntries: [firstEntry, finalEntry],
            dailyRecords: records,
            habitRevisions: [revision],
            calendar: Calendar(identifier: .gregorian),
            asOf: finalDay
        )

        XCTAssertEqual(average, 2)
    }

    private func points(
        on date: Date,
        habitId: UUID,
        revisions: [HabitRevision]
    ) -> Int {
        StatsEngine.pointsForDay(
            date: date,
            completedHabitIDs: [habitId],
            habitRevisions: revisions
        )
    }

    private func date(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        hour: Int = 12
    ) -> Date {
        guard let value = Calendar(identifier: .gregorian).date(from: DateComponents(
            timeZone: TimeZone(secondsFromGMT: 0),
            year: year,
            month: month,
            day: day,
            hour: hour
        )) else {
            preconditionFailure("Test date must be valid")
        }
        return value
    }
}
