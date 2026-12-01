import WidgetKit
import SwiftUI

/// Data model representing a timeline entry for the NOOR Prayer Widget.
struct PrayerWidgetEntry: TimelineEntry {
    let date: Date
    let prayerTitle: String
    let prayerTime: String
    let hijriDate: String
}

/// TimelineProvider reading synchronized prayer times from App Group UserDefaults.
struct PrayerWidgetProvider: TimelineProvider {
    // Shared App Group container identifier for NOOR iOS app and widget extension
    private let appGroupSuite = "group.org.noor.noor"

    func placeholder(in context: Context) -> PrayerWidgetEntry {
        PrayerWidgetEntry(
            date: Date(),
            prayerTitle: "الفجر",
            prayerTime: "05:12",
            hijriDate: "15 ربيع الآخر 1448"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerWidgetEntry) -> ()) {
        completion(readSharedEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerWidgetEntry>) -> ()) {
        let entry = readSharedEntry()
        // Refresh timeline periodically every 15 minutes or when refreshed via WidgetCenter
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date().addingTimeInterval(900)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func readSharedEntry() -> PrayerWidgetEntry {
        let sharedDefaults = UserDefaults(suiteName: appGroupSuite)
        let prayerTitle = sharedDefaults?.string(forKey: "widget_prayer_title") ?? "الصلاة القادمة"
        let prayerTime = sharedDefaults?.string(forKey: "widget_prayer_time") ?? "--:--"
        let hijriDate = sharedDefaults?.string(forKey: "widget_hijri_date") ?? ""
        return PrayerWidgetEntry(
            date: Date(),
            prayerTitle: prayerTitle,
            prayerTime: prayerTime,
            hijriDate: hijriDate
        )
    }
}

/// SwiftUI View rendering prayer times with NOOR signature Islamic design.
struct PrayerWidgetEntryView: View {
    var entry: PrayerWidgetProvider.Entry
    @Environment(\.colorScheme) var colorScheme

    // NOOR Brand Colors
    private let tealDeep = Color(red: 13/255, green: 92/255, blue: 82/255)
    private let tealDark = Color(red: 8/255, green: 56/255, blue: 50/255)
    private let goldAccent = Color(red: 197/255, green: 168/255, blue: 128/255)

    var body: some View {
        ZStack {
            // Elegant background gradient
            LinearGradient(
                gradient: Gradient(colors: [tealDeep, tealDark]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("نور • NOOR")
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .foregroundColor(goldAccent)
                    Spacer()
                    if !entry.hijriDate.isEmpty {
                        Text(entry.hijriDate)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.85))
                    }
                }

                Spacer()

                Text(entry.prayerTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.92))

                Text(entry.prayerTime)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color.white)

                HStack {
                    Text("الصلاة القادمة")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(Color.white.opacity(0.7))
                    Spacer()
                }
            }
            .padding(14)
        }
    }
}

@main
struct PrayerWidgetBundle: WidgetBundle {
    var body: some Widget {
        PrayerWidget()
    }
}

struct PrayerWidget: Widget {
    let kind: String = "PrayerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PrayerWidgetProvider()) { entry in
            PrayerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("مواقيت الصلاة • NOOR")
        .description("عرض الصلاة القادمة والتقويم الهجري على الشاشة الرئيسية.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
