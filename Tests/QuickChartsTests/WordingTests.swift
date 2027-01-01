//
//  WordingTests.swift
//  QuickChartsTests
//

import Foundation
import Testing
@testable import QuickCharts

struct WordingTests {

    private let whole = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0)).locale(Locale(identifier: "en_US"))

    @Test func oneTakesTheSingularUnit() {
        let sets = Measure(unit: "sets", singularUnit: "set", format: whole)
        #expect(sets.written(1) == "1 set")
        #expect(sets.written(0) == "0 sets")
        #expect(sets.written(12) == "12 sets")
    }

    /// What is on screen decides, not the figure behind it.
    @Test func aValueWrittenAsOneIsOne() {
        let halves = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...1)).locale(Locale(identifier: "en_US"))
        #expect(Measure(unit: "sets", singularUnit: "set", format: whole).written(1.04) == "1 set")
        #expect(Measure(unit: "sets", singularUnit: "set", format: halves).written(1.5) == "1.5 sets")
        #expect(Measure(unit: "sets", singularUnit: "set", format: halves).written(0.5) == "0.5 sets")
    }

    @Test func aUnitWithoutASingularStays() {
        #expect(Measure(unit: "kg", format: whole).written(1) == "1 kg")
        #expect(Measure(format: whole).written(1) == "1")
    }

    @Test func everyWordOfItsOwnIsInSpanish() throws {
        let folder = try #require(Bundle.module.path(forResource: "es", ofType: "lproj"))
        let words = try #require(Bundle(path: folder))
        for (english, spanish) in [
            ("Average", "Promedio"), ("Daily Average", "Promedio diario"), ("Total", "Total"), ("Range", "Rango"),
            ("No Data", "Sin datos"), ("W", "S"), ("Y", "A"), ("of %lld days", "de %lld días")
        ] {
            #expect(words.localizedString(forKey: english, value: nil, table: nil) == spanish)
        }
    }
}
