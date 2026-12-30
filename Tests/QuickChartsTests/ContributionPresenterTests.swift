//
//  ContributionPresenterTests.swift
//  QuickChartsTests
//

import Foundation
import Testing
@testable import QuickCharts

/// Which days the contribution chart's header describes, as the chart's width changes.
struct ContributionPresenterTests {

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Dublin")!
        calendar.firstWeekday = 2
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    /// Something logged on every day of the year up to `endDate`.
    private func makePresenter(endDate: Date) -> ContributionPresenter {
        let points = (0..<365).map { offset in
            TimeSeriesDatapoint(
                id: "\(offset)",
                date: calendar.date(byAdding: .day, value: -offset, to: endDate)!,
                value: 1
            )
        }
        return ContributionPresenter(
            data: [TimeSeries(name: "Training Days", data: points)],
            endDate: endDate,
            calendar: calendar
        )
    }

    @Test("Opens on sixteen weeks, ending with the current one")
    func opensOnSixteenWeeks() throws {
        let summary = try #require(makePresenter(endDate: date(2026, 12, 30)).rangeSummary)

        #expect(summary.dates == date(2026, 9, 14)..<date(2026, 12, 31))
        #expect(summary.label == "of 108 days")
        #expect(summary.row.point.value == 108)
    }

    @Test("The header counts every week of a chart that fits more than sixteen")
    func widerThanSixteenWeeks() throws {
        let presenter = makePresenter(endDate: date(2026, 12, 30))
        presenter.weeksVisible = 19

        let summary = try #require(presenter.rangeSummary)
        #expect(summary.dates == date(2026, 8, 24)..<date(2026, 12, 31))
        #expect(summary.label == "of 129 days")
        #expect(summary.row.point.value == 129)
        #expect(presenter.cells.contains { $0.date == date(2026, 8, 24) })
    }

    @Test("A chart that fits fewer weeks still ends with the current one")
    func narrowerThanSixteenWeeks() throws {
        let presenter = makePresenter(endDate: date(2026, 12, 30))
        presenter.weeksVisible = 10

        let summary = try #require(presenter.rangeSummary)
        #expect(summary.dates == date(2026, 10, 26)..<date(2026, 12, 31))
        #expect(summary.row.point.value == 66)
    }

    @Test("Widening a chart scrolled back to its oldest weeks stays inside what can be scrolled to")
    func widerAtTheOldestWeeks() {
        let presenter = makePresenter(endDate: date(2026, 12, 30))
        presenter.scrollPosition = presenter.fullDomain.lowerBound
        presenter.weeksVisible = 19

        #expect(presenter.scrollPosition == presenter.fullDomain.lowerBound)
        #expect(presenter.visibleStart == presenter.fullDomain.lowerBound)
    }

    @Test("Whole weeks are counted across a clock change", arguments: [
        // The clocks go forward on 29 March 2026 and back on 25 October 2026.
        (3, 2), (8, 31),
    ])
    func clockChange(month: Int, day: Int) throws {
        let presenter = makePresenter(endDate: date(2026, 12, 30))
        presenter.scrollPosition = date(2026, month, day)

        let summary = try #require(presenter.rangeSummary)
        #expect(summary.label == "of 112 days")
        #expect(summary.row.point.value == 112)
    }
}
