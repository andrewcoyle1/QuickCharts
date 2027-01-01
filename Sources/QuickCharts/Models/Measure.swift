//
//  Measure.swift
//  QuickCharts
//

import Foundation

/// How a value is written with its unit: "3 sets", "1 set", "82.5 kg".
nonisolated struct Measure: Sendable {
    /// Empty for none.
    var unit: String = ""
    /// The unit after a value written as 1. Empty to use `unit`.
    var singularUnit: String = ""
    var format: FloatingPointFormatStyle<Double> = .number.precision(.fractionLength(1))

    /// The word after `value`. It goes by what the reader sees: 1.04 written as "1" is one set.
    func unit(for value: Double) -> String {
        guard !singularUnit.isEmpty, value > 0, value.formatted(format) == 1.0.formatted(format) else { return unit }
        return singularUnit
    }

    /// The value with its unit, as VoiceOver reads it.
    func written(_ value: Double) -> String {
        let unit = unit(for: value)
        return unit.isEmpty ? value.formatted(format) : "\(value.formatted(format)) \(unit)"
    }
}
