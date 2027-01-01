/**
 * [INPUT]: depends on SwiftUI, PrayerManager, LocationManager, HijriCalendarManager, DeenColor, DeenType
 * [OUTPUT]: exports MonthlyCalendarView and DayPrayerSchedule
 * [POS]: monthly prayer schedule view under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct DayPrayerSchedule: Identifiable, Equatable {
    static func == (lhs: DayPrayerSchedule, rhs: DayPrayerSchedule) -> Bool {
        lhs.date == rhs.date && lhs.times.fajr == rhs.times.fajr
    }
    let id = UUID()
    let date: Date
    let gregorianDay: Int
    let weekday: String
    let hijriInfo: HijriDateInfo
    let times: PrayerTimes
    let isToday: Bool
}

struct MonthlyCalendarView: View {

    @EnvironmentObject var prayerManager: PrayerManager
    @StateObject private var locationManager = LocationManager()
    @State private var selectedMonthOffset: Int = 0

    private let calendar = Calendar.current

    private var currentMonthDate: Date {
        calendar.date(byAdding: .month, value: selectedMonthOffset, to: Date()) ?? Date()
    }

    private var monthYearTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonthDate)
    }

    private var hijriMonthTitle: String {
        let hijri = HijriCalendarManager.shared.getHijriDate(for: currentMonthDate)
        return "\(hijri.monthNameEn) \(hijri.year) AH"
    }

    private var daysInMonth: [DayPrayerSchedule] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonthDate),
              let daysRange = calendar.range(of: .day, in: .month, for: currentMonthDate) else {
            return []
        }

        let weekdayFormatter = DateFormatter()
        weekdayFormatter.dateFormat = "EEE"
        let today = Date()

        return daysRange.compactMap { day -> DayPrayerSchedule? in
            guard let dayDate = calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start) else {
                return nil
            }

            let hijri = HijriCalendarManager.shared.getHijriDate(for: dayDate)
            let lat = locationManager.latitude != 0 ? locationManager.latitude : nil
            let lon = locationManager.longitude != 0 ? locationManager.longitude : nil
            let times = prayerManager.timesForDate(dayDate, latitude: lat, longitude: lon)
            let isToday = calendar.isDate(dayDate, inSameDayAs: today)

            return DayPrayerSchedule(
                date: dayDate,
                gregorianDay: day,
                weekday: weekdayFormatter.string(from: dayDate),
                hijriInfo: hijri,
                times: times,
                isToday: isToday
            )
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    selectedMonthOffset -= 1
                } label: {
                    Image(systemName: "chevron.left")
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                        .padding(8)
                }
                .buttonStyle(.plain)

                Spacer()

                VStack(spacing: 2) {
                    Text(monthYearTitle)
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.ink)

                    Text(hijriMonthTitle)
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                }

                Spacer()

                Button {
                    selectedMonthOffset += 1
                } label: {
                    Image(systemName: "chevron.right")
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                        .padding(8)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(DeenColor.surface)

            HStack(spacing: 4) {
                Text("Day")
                    .frame(width: 44, alignment: .leading)
                Text("Fajr")
                    .frame(maxWidth: .infinity)
                Text("Dhuhr")
                    .frame(maxWidth: .infinity)
                Text("Asr")
                    .frame(maxWidth: .infinity)
                Text("Maghrib")
                    .frame(maxWidth: .infinity)
                Text("Isha")
                    .frame(maxWidth: .infinity)
            }
            .font(DeenType.label(.bold))
            .foregroundStyle(DeenColor.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(DeenColor.canvas)

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 6) {
                    ForEach(daysInMonth) { day in
                        HStack(spacing: 4) {
                            Text("\(day.gregorianDay) \(day.weekday)")
                                .font(DeenType.label(day.isToday ? .bold : .regular))
                                .foregroundStyle(day.isToday ? DeenColor.terracotta : DeenColor.ink)
                                .frame(width: 44, alignment: .leading)

                            Text(day.times.fajr)
                                .frame(maxWidth: .infinity)
                            Text(day.times.dhuhr)
                                .frame(maxWidth: .infinity)
                            Text(day.times.asr)
                                .frame(maxWidth: .infinity)
                            Text(day.times.maghrib)
                                .frame(maxWidth: .infinity)
                            Text(day.times.isha)
                                .frame(maxWidth: .infinity)
                        }
                        .font(DeenType.label(day.isToday ? .bold : .regular))
                        .foregroundStyle(day.isToday ? DeenColor.terracotta : DeenColor.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(day.isToday ? DeenColor.surface : DeenColor.canvas)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 24)
            }
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .navigationTitle("Monthly Schedule")
        .navigationBarTitleDisplayMode(.inline)
    }
}
