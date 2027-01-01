# QuickCharts

Health-style, scrolling time-series charts for SwiftUI. Hand a chart your readings and it gives you the whole Apple Health experience:
- a range picker (D / W / M / 6M / Y)
- a live summary header
- paged horizontal scrolling that snaps to days, weeks and months
- press-and-hold selection with a callout

Every part can be configured.

<p>
  <img src="Docs/line-and-bar.png" width="200" alt="A line chart with a shaded band above a bar chart">
  <img src="Docs/range.png" width="200" alt="A range chart of heart rate">
  <img src="Docs/stacked-bar.png" width="200" alt="A stacked bar chart of steps">
</p>
<p>
  <img src="Docs/area.png" width="200" alt="An area chart of distance">
  <img src="Docs/day.png" width="200" alt="Hourly bars on the day range">
  <img src="Docs/scatter.png" width="200" alt="A year of weight readings as a scatter chart">
</p>

## Features

- **Nine chart types:** line (with an optional band), bar, stacked bar, combo (bars with a line over them), area, range, scatter, step, and a contribution grid of a square per day.
- **Five ranges:** a day with hourly buckets, a week, a month, six months with weekly buckets, and a year with monthly buckets. You choose which ones each chart offers.
- **Aggregation:** readings are averaged, totalled, spanned (lowest to highest) or left raw. The header can show the range's figure or the daily average, like Health's steps.
- **A y axis that fits what's on screen:** once scrolling settles, the axis refits to the period in view, like Health. Lines, points, steps and ranges fit their values at both ends; bars and areas keep zero and fit their top.
- **Built for large histories:** only a few screens of data around the visible range are bucketed and plotted, and scrolling doesn't redraw the chart on every frame.
- **Health-style screen:** `ChartScreen` puts the chart in an edge-to-edge top section whose colour carries on up behind the navigation bar, even when you pull down.
- **Rows that highlight:** value rows under the chart mark their readings on it when tapped, and a "Show More" sheet keeps the chart pinned above more rows, like Health's detail screens.
- **Live data:** pass new data in and the chart redraws, keeping its range and scroll position.
- **Accessibility:** a VoiceOver audio graph and data table, and header figures read as sentences.
- **Localized:** the charts' own words are in English and Spanish. Pass series names and units already translated.
- **Tested:** unit tests cover the aggregation, bucketing, calendar and wording logic, including daylight-saving weeks and 12- and 24-hour locales.

## Requirements

- iOS 18 or later
- Xcode 26 or later (Swift tools 6.2)

## Installation

Add the package with Swift Package Manager.

- **In Xcode:** choose **File › Add Package Dependencies…** and enter `https://github.com/andrewcoyle1/QuickCharts`.
- **In a `Package.swift`:**

  ```swift
  dependencies: [
      .package(url: "https://github.com/andrewcoyle1/QuickCharts", from: "0.2.0"),
  ],
  targets: [
      .target(name: "MyApp", dependencies: ["QuickCharts"]),
  ]
  ```

## Quick start

```swift
import QuickCharts
import SwiftUI

struct StepsView: View {
    let steps: [TimeSeries]

    var body: some View {
        NavigationStack {
            ChartScreen(title: "Steps") {
                BarChart(
                    data: steps,
                    configuration: ChartConfiguration(
                        aggregation: .sum,
                        summary: .dailyAverage,
                        unit: "steps",
                        valueFormat: .number.precision(.fractionLength(0)),
                        goal: 10_000
                    )
                )
            }
        }
    }
}
```

## Data

A chart takes one or more `TimeSeries`. Each is a named set of readings, with an optional band.

```swift
let heartRate = TimeSeries(
    name: "Resting",
    data: readings.map { TimeSeriesDatapoint(date: $0.date, value: $0.bpm) }
)

// A band, e.g. an error margin, drawn behind a line chart's line:
let weight = TimeSeries(name: "Weight", data: points)
    .withBand { ($0.value - 0.5)...($0.value + 0.5) }
```

- **Order:** readings can be in any order.
- **Names:** each series' name labels it in the header and callout, beside a dot in its colour, and also identifies it, so keep names unique within a chart.
- **Threads:** the model types are `Sendable` and `nonisolated`, so you can build them on any thread, such as in a HealthKit query's completion handler.

Charts pick up new data passed to them later, keeping the selected range and scroll position:

```swift
@State private var data: [TimeSeries] = []

var body: some View {
    LineChart(data: data)
        .task { data = await loadReadings() }
}
```

## Chart types

| Chart | Draws | Typical data |
|---|---|---|
| `LineChart` | A smoothed line per series, with its band shaded behind it | Averages with an error margin |
| `BarChart` | A bar per bucket, series side by side | Exercise minutes, daily totals |
| `StackedBarChart` | One bar per bucket, series stacked. Defaults to `.sum` | Active + resting energy |
| `ComboChart` | Bars with the series you name drawn as lines over them | Calories eaten against calories burned |
| `AreaChart` | A filled area per series, fading towards the bottom | Distance, cumulative values |
| `RangeChart` | A capsule from each bucket's lowest to highest reading. Always uses `.range` | Heart rate |
| `ScatterChart` | Every raw reading, centred in its day. Always uses `.none` | Weight, blood pressure |
| `StepChart` | A line that holds its value across each bucket | Targets, settings |
| `ContributionChart` | A square per day, shaded by how far it got towards the goal | Days logged, streaks |

The first eight share the same picker, header, scrolling, snapping, selection callout and axes, and all take `init(data:configuration:)` — except `ComboChart`, which also takes the names of the series to draw as lines:

```swift
ComboChart(
    data: [intake, expenditure],
    lineSeries: ["Expenditure"],
    configuration: ChartConfiguration(unit: "kcal")
)
```

Its line is a series like any other, so it appears in the header, the callout and the accessory rows, and a row can highlight it. Use `ChartConfiguration.goal` instead when the level to compare against is a single fixed number rather than one that moves with the data.

`ContributionChart` is the one that reads differently. It asks whether a day happened at all, so it draws a week per column and seven weekdays down the rows, each square shaded by how far that day got towards `goal`:

```swift
ContributionChart(
    data: [workouts],
    configuration: ChartConfiguration(aggregation: .sum, unit: "workouts", goal: 1)
)
```

It scrolls, snaps and inspects like the rest — the header counts the logged days on screen and updates as you scroll, and press-and-hold puts a callout on the day under your finger — but there is no range picker, because a day is a day at whatever zoom. Squares are a fixed size, so how much history fits follows from the width. Only the first series is plotted; the array is there to match the other charts' shape. For a small static grid inside a card, where the whole thing is one tap target, use `ContributionGridView`, which draws the same squares with no scrolling or selection. It takes a `ContributionGrid`, which you build from a dated `TimeSeries` or, when you hold a day-by-day array and have no dates to hand, from `values:`.

### Thumbnails

For a summary card whose whole surface is one button that opens the full chart, use `ChartThumbnail`: the same data drawn with nothing to operate — no picker, header, axes, scrolling or selection — and it takes no touches, so it never fights the card for the press.

```swift
ChartThumbnail(data: [weight], style: .line, colors: [.purple])            // line over a fading area
ChartThumbnail(data: [protein, carbs, fat], style: .bars, colors: [...])   // bars, stacked
ChartThumbnail(data: [intake, burned], style: .combo(lineSeries: ["Burned"]), colors: [...])
ProgressThumbnail(value: 112, target: 150, maxValue: 180, color: .red)     // one value against a target
```

Each reading is one mark per day, drawn as given, so pass the window the card describes. A zero bar draws as a short grey stub, so a week with rest days still shows seven slots. A line fits its own values rather than zero. It is 36 pt tall unless you pass `height:`.

## Configuration

Every setting of `ChartConfiguration` has a default, so pass only the ones you need.

| Setting | Default | What it does |
|---|---|---|
| `aggregation` | `.average` | How readings are combined into each bucket and the callout: `.average`, `.sum`, `.range` or `.none` |
| `summary` | `.combined` | What the header shows: the readings on screen combined (`.combined`), or each day's figure averaged (`.dailyAverage`) |
| `unit` | none | Shown after each value, e.g. `"steps"` or `"BPM"` |
| `singularUnit` | none | Shown instead of `unit` after a value written as 1, e.g. `"set"`. Leave it out for units that don't change, such as `"kg"` |
| `valueFormat` | one decimal place | How values are written in the header and callout |
| `availableScales` | all five | The ranges the picker offers, always in D, W, M, 6M, Y order. With only one, the picker is hidden |
| `initialScale` | `.week` | The range the chart opens on. If it isn't available, the chart opens on the first range that is |
| `seriesColors` | blue, green, orange, purple, pink | One colour per series, repeating if there are more series |
| `goal` | none | A dashed line with its value labelled on the y axis. The axis stretches to include it |
| `height` | 160 | The plot's height, not counting the picker and header |
| `accessibilityTitle` | none | What VoiceOver calls the chart |

Some data doesn't suit every range. For example, a weight trend with one reading a day has nothing to show on D:

```swift
ScatterChart(
    data: weight,
    configuration: ChartConfiguration(unit: "kg", availableScales: [.week, .month, .sixMonths, .year])
)
```

The configuration is read once, when the chart first appears. To change it later, give the chart a new `.id(…)`.

## Screens

`ChartScreen` lays a chart out like a Health detail screen:
- **Chart section:** the chart sits in an edge-to-edge top section, and that section's colour carries on up behind the navigation bar.
- **Further sections:** they follow below with the usual inset look.
- **Navigation stack:** put it in a `NavigationStack`.
- **Toolbar:** add toolbar items the usual way.

```swift
ChartScreen(title: "Steps") {
    StackedBarChart(data: steps)
} sections: {
    Section("Highlights") {
        Text("You walked more this week than last.")
    }
}
.toolbar {
    ToolbarItem(placement: .topBarTrailing) {
        Button("Add Data", systemImage: "plus") { … }
    }
}
```

### Rows under the chart

Pass `accessories` to put rows or buttons under the chart, on the chart's colour.
- **`ChartValueRow`:** a label and a value in a capsule.
- **`ChartTextButton`:** a plain button in the accent colour.

Give a row a `ChartHighlight` of readings, per series, and tapping the row shows them on the chart, like tapping "Latest" in Health:
- **The row** fills with the highlight's colour.
- **The chart** greys out its own marks and puts a dot on each reading, in its series' colour and labelled with its value. Each dot sits over its own series' bar or capsule.
- **Scrolling:** if none of the readings are on screen, the chart scrolls to them. The highlight stays when the range changes.
- **VoiceOver** announces the readings.

Tapping the row again, or tapping another row, clears the highlight.

Pass `moreRows` as well and a "Show More Heart Rate Data" button appears under the accessories. It opens a sheet with the chart pinned at the top, on the same range and scroll position, and the rows scrolling under it. Rows with highlights work there too. A range or scroll change made in the sheet carries back to the screen when the sheet closes.

<p>
  <img src="Docs/highlight.png" width="200" alt="A range chart greyed out, with the latest reading of each series marked by a labelled dot, and the selected Latest row filled blue">
  <img src="Docs/show-more.png" width="200" alt="The Show More sheet: the chart pinned at the top, with rows for the latest, lowest and highest readings under it">
</p>

```swift
ChartScreen(title: "Heart Rate") {
    RangeChart(data: [heartRate], configuration: ChartConfiguration(unit: "BPM", seriesColors: [.pink]))
} accessories: {
    latestRow
} moreRows: {
    latestRow
    ChartValueRow("Resting Rate", value: "36", unit: "BPM",
                  highlight: ChartHighlight(points: ["Heart Rate": resting], color: .pink))
} sections: {
    …
}

var latestRow: some View {
    ChartValueRow("Latest: 12:50 p.m.", value: "38", unit: "BPM",
                  highlight: ChartHighlight(points: ["Heart Rate": [latest]], color: .pink))
}
```

Other buttons among the accessories need `.buttonStyle(.borderless)`. They share a list row with the chart, so without it a tap anywhere in that row triggers them.

To build your own layout with the same top colour, mark the view whose top edge the colour should reach with `.topFillEdge()`, and apply `.topFill(_:)` to the enclosing `List`.

## Accessibility

- **Audio graph and data table:** each chart provides both to VoiceOver, named by `accessibilityTitle`.
- **Header and callout:** each series in them is read as one sentence, for example "Resting, 62 BPM, from 55 to 71".
- **Reduce Motion:** the selection callout honours it.
- **Highlights:** a selected row reads as selected, and VoiceOver announces the readings it marks on the chart, for example "Resting, 36 BPM."

## Platform notes

- **iOS 18–25:** a single list section's margins can't be changed before iOS 26. So `ChartScreen` places the chart in a full-width section header instead, measuring the margin it needs to widen past. The screen looks the same as on iOS 26.
- **Bars, ranges and centred points:** on iOS 18, Swift Charts' fast whole-series plots crash at layout if given a bucket `unit:`. So bars and range capsules are drawn one mark per bucket. That's a few hundred marks at most, since only the loaded range is plotted.

## Previews and sample data

`TimeSeries.samples(readingsPerDay:)` returns two random series covering the past year, and `TimeSeries.mock(…)` returns one. Both are meant for previews and demos:

```swift
#Preview {
    NavigationStack {
        ChartScreen(title: "Heart Rate") {
            RangeChart(data: TimeSeries.samples(readingsPerDay: 12))
        }
    }
}
```

## Development

- **Tests:** the package builds for iOS only, so run its tests on a simulator:

  ```sh
  xcodebuild test -scheme QuickCharts -destination 'platform=iOS Simulator,name=iPhone 16'
  ```

- **Previews:** each chart type's file has a SwiftUI preview built from the sample data, which is the quickest way to try changes.

## License

QuickCharts is available under the MIT license. See [LICENSE](LICENSE).
