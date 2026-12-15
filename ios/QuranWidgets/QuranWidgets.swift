import SwiftUI
import UIKit
import WidgetKit

// Home-screen widgets. The Flutter app (HomeWidgetSync) writes pre-formatted
// Arabic data to the shared App Group; these views only pick and show it.

private let appGroup = "group.com.mohamedwagdy4153.quran"
private let green = Color(red: 0x38 / 255, green: 0x73 / 255, blue: 0x3B / 255)
private let greenDark = Color(red: 0x2B / 255, green: 0x5A / 255, blue: 0x2E / 255)
private let cream = Color(red: 0xF6 / 255, green: 0xE7 / 255, blue: 0xC4 / 255)
private let muted = Color(red: 0xCF / 255, green: 0xE3 / 255, blue: 0xD0 / 255)

private enum Store {
  static func string(_ key: String) -> String? {
    UserDefaults(suiteName: appGroup)?.string(forKey: key)
  }

  /// The link the app saved under [key], or one to [route].
  static func link(_ key: String, route: String) -> URL {
    if let s = string(key), let url = URL(string: s) { return url }
    let to = route.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
    return URL(string: "quranapp://open?to=\(to)&homeWidget")!
  }

  /// "20261215", like the app's keys.
  static func dayKey(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyyMMdd"
    return f.string(from: date)
  }
}

// The extension targets iOS 17+ (containerBackground, contentMarginsDisabled).
private extension View {
  func widgetBackground() -> some View {
    containerBackground(for: .widget) {
      LinearGradient(colors: [green, greenDark], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
  }
}

// MARK: - Next prayer

private struct PrayerItem: Decodable {
  let name: String
  let time: String
  let at: Double
  let day: Int
  let adhan: Bool
  var date: Date { Date(timeIntervalSince1970: at / 1000) }
}

private struct PrayerData: Decodable {
  let city: String
  let items: [PrayerItem]

  static func load() -> PrayerData? {
    guard let json = Store.string("prayer")?.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(PrayerData.self, from: json)
  }

  static let sample = PrayerData(city: "القاهرة", items: [
    .init(name: "الفجر", time: "٥:٠٢ ص", at: 0, day: 0, adhan: true),
    .init(name: "الشروق", time: "٦:٢٧ ص", at: 0, day: 0, adhan: false),
    .init(name: "الظهر", time: "١٢:٠٥ م", at: 4e15, day: 0, adhan: true),
    .init(name: "العصر", time: "٣:٠٨ م", at: 4e15, day: 0, adhan: true),
    .init(name: "المغرب", time: "٥:٤٤ م", at: 4e15, day: 0, adhan: true),
    .init(name: "العشاء", time: "٧:٠٢ م", at: 4e15, day: 0, adhan: true),
  ])

  /// Index of the first prayer still ahead of [now].
  func nextIndex(after now: Date) -> Int? {
    items.firstIndex { $0.adhan && $0.date > now }
  }
}

private struct PrayerEntry: TimelineEntry {
  let date: Date
  let data: PrayerData?
}

private struct PrayerProvider: TimelineProvider {
  func placeholder(in context: Context) -> PrayerEntry { PrayerEntry(date: Date(), data: .sample) }

  func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
    completion(PrayerEntry(date: Date(), data: PrayerData.load() ?? .sample))
  }

  /// One entry now and one right after each coming prayer, so "next" moves on.
  func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
    let now = Date()
    let data = PrayerData.load()
    var entries = [PrayerEntry(date: now, data: data)]
    for item in data?.items ?? [] where item.adhan && item.date > now {
      entries.append(PrayerEntry(date: item.date.addingTimeInterval(5), data: data))
      if entries.count >= 20 { break }
    }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

private struct PrayerView: View {
  @Environment(\.widgetFamily) var family
  let entry: PrayerEntry

  var body: some View {
    content
      .environment(\.layoutDirection, .rightToLeft)
      .environment(\.locale, Locale(identifier: "ar"))
      .widgetBackground()
      .widgetURL(Store.link("prayer.link", route: "/prayer"))
  }

  @ViewBuilder
  private var content: some View {
    if let data = entry.data, let next = data.nextIndex(after: entry.date) {
      let item = data.items[next]
      VStack(alignment: .leading, spacing: 4) {
        HStack {
          Text("الصلاة الجاية").font(.caption2).foregroundStyle(muted)
          Spacer()
          Text(data.city).font(.caption2).foregroundStyle(cream).lineLimit(1)
        }
        Spacer(minLength: 0)
        if family == .systemSmall {
          Text(item.name).font(.title.bold()).foregroundStyle(.white)
          Text(item.time).font(.title3).foregroundStyle(cream)
          Text(item.date, style: .relative).font(.caption2).foregroundStyle(muted).lineLimit(1)
        } else {
          HStack(alignment: .firstTextBaseline) {
            Text(item.name).font(.largeTitle.bold()).foregroundStyle(.white)
            Spacer()
            Text(item.time).font(.title2).foregroundStyle(.white)
          }
          Spacer(minLength: 0)
          HStack(spacing: 2) {
            ForEach(Array(data.items.enumerated()).filter { $0.element.day == item.day }, id: \.offset) { i, p in
              VStack(spacing: 1) {
                Text(p.name).font(.system(size: 10)).foregroundStyle(i == next ? cream : muted)
                Text(p.time).font(.system(size: 11, weight: .bold)).foregroundStyle(i == next ? cream : .white)
              }
              .lineLimit(1)
              .minimumScaleFactor(0.7)
              .frame(maxWidth: .infinity)
              .padding(.vertical, 4)
              .background(i == next ? Color.white.opacity(0.15) : .clear, in: RoundedRectangle(cornerRadius: 8))
            }
          }
          .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
        }
      }
    } else {
      Text(entry.data == nil ? "حدد مكانك من التطبيق عشان نعرض المواقيت" : "افتح التطبيق عشان نحدّث المواقيت")
        .font(.callout).foregroundStyle(.white).multilineTextAlignment(.center)
    }
  }
}

struct NextPrayerWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "NextPrayerWidget", provider: PrayerProvider()) { PrayerView(entry: $0) }
      .configurationDisplayName("الصلاة الجاية")
      .description("الصلاة الجاية ومواقيت النهارده")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}

// MARK: - Wird

private struct WirdEntry: TimelineEntry {
  let date: Date
  let title: String
  let line: String
  let sub: String
  let progress: Double

  static let invitation = WirdEntry(date: Date(), title: "ختمة القرآن", line: "ابدأ ختمة",
                                    sub: "اختار مدة ونقسملك المصحف أوراد يومية", progress: 0)

  static func load() -> WirdEntry {
    guard let json = Store.string("wird")?.data(using: .utf8),
          let o = try? JSONSerialization.jsonObject(with: json) as? [String: Any] else { return invitation }
    return WirdEntry(date: Date(), title: o["title"] as? String ?? "", line: o["line"] as? String ?? "",
                     sub: o["sub"] as? String ?? "", progress: Double(o["progress"] as? Int ?? 0) / 100)
  }
}

private struct WirdProvider: TimelineProvider {
  func placeholder(in context: Context) -> WirdEntry { .invitation }
  func getSnapshot(in context: Context, completion: @escaping (WirdEntry) -> Void) { completion(.load()) }
  // Changes only when the app saves a new wird (it reloads the widget).
  func getTimeline(in context: Context, completion: @escaping (Timeline<WirdEntry>) -> Void) {
    completion(Timeline(entries: [.load()], policy: .never))
  }
}

private struct WirdView: View {
  let entry: WirdEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(entry.title).font(.caption.bold()).foregroundStyle(cream)
      Spacer(minLength: 0)
      Text(entry.line).font(.title2.bold()).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.7)
      Text(entry.sub).font(.caption2).foregroundStyle(muted).lineLimit(2)
      Spacer(minLength: 0)
      ProgressView(value: entry.progress).tint(cream)
    }
    .environment(\.layoutDirection, .rightToLeft)
      .environment(\.locale, Locale(identifier: "ar"))
    .widgetBackground()
    .widgetURL(Store.link("wird.link", route: "/quran/khatma"))
  }
}

struct WirdWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "WirdWidget", provider: WirdProvider()) { WirdView(entry: $0) }
      .configurationDisplayName("ورد اليوم")
      .description("ورد الختمة بتاع النهارده")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}

// MARK: - Ayah of the day

private struct AyahEntry: TimelineEntry {
  let date: Date
  let image: UIImage?
  let link: URL

  /// Newest rendered day not after [date], else the oldest one.
  static func load(for date: Date) -> AyahEntry {
    let days = (Store.string("ayah.days") ?? "").split(separator: ",").map(String.init).sorted()
    let today = Store.dayKey(date)
    let day = days.last { $0 <= today } ?? days.first
    let image = day.flatMap { Store.string("ayah.img.\($0)") }.flatMap { UIImage(contentsOfFile: $0) }
    let link = Store.link(day.map { "ayah.link.\($0)" } ?? "ayah.link", route: "/quran")
    return AyahEntry(date: date, image: image, link: link)
  }
}

private struct AyahProvider: TimelineProvider {
  func placeholder(in context: Context) -> AyahEntry {
    AyahEntry(date: Date(), image: nil, link: Store.link("ayah.link", route: "/quran"))
  }

  func getSnapshot(in context: Context, completion: @escaping (AyahEntry) -> Void) {
    completion(.load(for: Date()))
  }

  /// Today, then each coming midnight (the app renders a few days ahead).
  func getTimeline(in context: Context, completion: @escaping (Timeline<AyahEntry>) -> Void) {
    let cal = Calendar.current
    let start = cal.startOfDay(for: Date())
    var entries = [AyahEntry.load(for: Date())]
    for i in 1...3 {
      if let d = cal.date(byAdding: .day, value: i, to: start) { entries.append(.load(for: d)) }
    }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

private struct AyahView: View {
  let entry: AyahEntry

  var body: some View {
    Group {
      if let image = entry.image {
        Image(uiImage: image).resizable().scaledToFit()
      } else {
        VStack(spacing: 6) {
          Text("آية اليوم").font(.headline).foregroundStyle(cream)
          Text("افتح التطبيق مرة عشان تظهر آية اليوم").font(.callout).foregroundStyle(.white)
        }
        .multilineTextAlignment(.center)
      }
    }
    .widgetBackground()
    .widgetURL(entry.link)
  }
}

struct AyahWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "AyahWidget", provider: AyahProvider()) { AyahView(entry: $0) }
      .configurationDisplayName("آية اليوم")
      .description("آية جديدة من القرآن كل يوم")
      .supportedFamilies([.systemMedium])
      .contentMarginsDisabled()
  }
}

@main
struct QuranWidgetsBundle: WidgetBundle {
  var body: some Widget {
    NextPrayerWidget()
    WirdWidget()
    AyahWidget()
  }
}
