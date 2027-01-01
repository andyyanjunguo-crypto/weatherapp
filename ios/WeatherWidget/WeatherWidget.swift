import SwiftUI
import WidgetKit

// The iOS home-screen widget. It shows what the app last saved through the
// home_widget plugin, in the App Group shared by the app and this extension.
// See ios/WeatherWidget/README.md for adding the extension in Xcode.

private let appGroup = "group.com.example.weatherApp"

struct WeatherEntry: TimelineEntry {
  let date: Date
  let location: String
  let symbol: String
  let temperature: String
  let condition: String
  let highLow: String
  let updated: String

  static let placeholder = WeatherEntry(
    date: Date(),
    location: "London",
    symbol: "⛅",
    temperature: "8°",
    condition: "Partly cloudy",
    highLow: "H 9° · L 3°",
    updated: "Updated 14:45"
  )

  static func load() -> WeatherEntry {
    let data = UserDefaults(suiteName: appGroup)
    func read(_ key: String, _ fallback: String) -> String {
      data?.string(forKey: key) ?? fallback
    }
    return WeatherEntry(
      date: Date(),
      location: read("location", "Weather"),
      symbol: read("symbol", ""),
      temperature: read("temperature", "--"),
      condition: read("condition", "Open the app to load the weather"),
      highLow: read("highLow", ""),
      updated: read("updated", "")
    )
  }
}

struct WeatherProvider: TimelineProvider {
  func placeholder(in context: Context) -> WeatherEntry { .placeholder }

  func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
    completion(context.isPreview ? .placeholder : .load())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
    // The app and its background refresh ask WidgetKit to reload when
    // there is new weather, so no schedule is needed here.
    completion(Timeline(entries: [.load()], policy: .never))
  }
}

struct WeatherWidgetView: View {
  let entry: WeatherEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(entry.location).font(.headline).lineLimit(1)
      Spacer(minLength: 0)
      HStack(spacing: 6) {
        Text(entry.symbol).font(.title)
        Text(entry.temperature).font(.system(size: 38, weight: .regular))
      }
      Text(entry.condition).font(.footnote).lineLimit(1)
      Text(entry.highLow).font(.caption)
      Text(entry.updated).font(.caption2).opacity(0.7)
    }
    .foregroundStyle(.white)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .containerBackground(for: .widget) {
      LinearGradient(
        colors: [Color(red: 0.23, green: 0.48, blue: 0.84), Color(red: 0.10, green: 0.23, blue: 0.45)],
        startPoint: .top,
        endPoint: .bottom
      )
    }
  }
}

@main
struct WeatherWidget: Widget {
  // Must match HomeWidgetDataSource.iOSWidgetKind in Dart.
  let kind = "WeatherWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: WeatherProvider()) { entry in
      WeatherWidgetView(entry: entry)
    }
    .configurationDisplayName("Weather")
    .description("Current weather for the place shown in the app.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
