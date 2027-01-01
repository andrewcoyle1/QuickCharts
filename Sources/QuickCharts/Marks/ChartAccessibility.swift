//
//  ChartAccessibility.swift
//  QuickCharts
//
//  Created by Andrew Coyle on 19/09/2026.
//

import Accessibility
import SwiftUI

/// Describes the plotted data to VoiceOver, which uses it for the chart's audio graph and data
/// table. Covers the loaded range (a few screens either side of what's visible), bucketed as drawn.
struct TimeSeriesChartDescriptor: AXChartDescriptorRepresentable {
    let title: String
    let series: [TimeSeries]
    /// Lines join their points; bars, ranges and scatter points stand alone.
    let isContinuous: Bool
    let dates: ClosedRange<Date>
    let values: ClosedRange<Double>
    let dateFormat: Date.FormatStyle
    let measure: Measure

    func makeChartDescriptor() -> AXChartDescriptor {
        let xAxis = AXNumericDataAxisDescriptor(
            title: String(localized: "Date", bundle: .module),
            range: dates.lowerBound.timeIntervalSinceReferenceDate...dates.upperBound.timeIntervalSinceReferenceDate,
            gridlinePositions: []
        ) { [dateFormat] in
            Date(timeIntervalSinceReferenceDate: $0).formatted(dateFormat)
        }
        let yAxis = AXNumericDataAxisDescriptor(
            title: measure.unit.isEmpty ? String(localized: "Value", bundle: .module) : measure.unit,
            range: values,
            gridlinePositions: []
        ) { [measure] in
            measure.written($0)
        }
        return AXChartDescriptor(
            title: title,
            summary: nil,
            xAxis: xAxis,
            yAxis: yAxis,
            additionalAxes: [],
            series: series.map { series in
                AXDataSeriesDescriptor(
                    name: series.name,
                    isContinuous: isContinuous,
                    dataPoints: series.sortedByDate.map {
                        AXDataPoint(x: $0.date.timeIntervalSinceReferenceDate, y: $0.value)
                    }
                )
            }
        )
    }
}

extension SelectionRow {
    /// "7.6 kcal, from 6.6 to 8.6": what VoiceOver reads for this series in the header or callout.
    func accessibilityValue(_ measure: Measure) -> String {
        let value = measure.written(point.value)
        guard let band else { return value }
        return String(
            localized: "\(value), from \(band.lower.formatted(measure.format)) to \(band.upper.formatted(measure.format))",
            bundle: .module
        )
    }
}
