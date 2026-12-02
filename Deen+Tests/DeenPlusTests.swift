/**
 * [INPUT]: depends on XCTest and @testable import Deen (PrayTimes, PrayerTimes, SurahMetadata, HijriCalendarManager)
 * [OUTPUT]: provides offline unit tests verifying prayer calculation, night timings, Quran metadata, and Hijri calendar behavior
 * [POS]: unit test suite for the Deen+ application target
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import XCTest
@testable import Deen

@MainActor
final class DeenPlusTests: XCTestCase {

    func testPrayTimesCalculatesValidOrderedTimesForMakkah() async {
        let calculator = PrayTimes(method: "Makkah", juristic: .Standard, highLats: .NightMiddle)
        let components = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 3 * 3600),
            year: 2026,
            month: 6,
            day: 15,
            hour: 12,
            minute: 0
        )
        let date = try! XCTUnwrap(components.date)
        let results = calculator.calculateTimes(for: [21.4225, 39.8262], date: date, timeZone: 3.0, format: "24h")

        XCTAssertFalse(results.isEmpty)

        func minutes(for type: PrayTimes.TimeName) -> Int? {
            guard let raw = results.first(where: { $0.type == type })?.formattedTime else { return nil }
            let parts = raw.split(separator: ":").compactMap { Int($0) }
            guard parts.count == 2 else { return nil }
            return parts[0] * 60 + parts[1]
        }

        let fajr = try! XCTUnwrap(minutes(for: .fajr))
        let sunrise = try! XCTUnwrap(minutes(for: .sunrise))
        let dhuhr = try! XCTUnwrap(minutes(for: .dhuhr))
        let asr = try! XCTUnwrap(minutes(for: .asr))
        let maghrib = try! XCTUnwrap(minutes(for: .maghrib))
        let isha = try! XCTUnwrap(minutes(for: .isha))

        XCTAssertLessThan(fajr, sunrise)
        XCTAssertLessThan(sunrise, dhuhr)
        XCTAssertLessThan(dhuhr, asr)
        XCTAssertLessThan(asr, maghrib)
        XCTAssertLessThan(maghrib, isha)
    }

    func testHanafiAsrIsLaterThanStandardAsr() async {
        let date = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 4,
            day: 10,
            hour: 12
        ).date!

        let standard = PrayTimes(method: "ISNA", juristic: .Standard)
        let hanafi = PrayTimes(method: "ISNA", juristic: .Hanafi)

        let standardAsr = standard.calculateTimes(for: [41.8781, -87.6298], date: date, timeZone: -5.0, format: "Float")
            .first(where: { $0.type == .asr })?.time ?? 0
        let hanafiAsr = hanafi.calculateTimes(for: [41.8781, -87.6298], date: date, timeZone: -5.0, format: "Float")
            .first(where: { $0.type == .asr })?.time ?? 0

        XCTAssertGreaterThan(hanafiAsr, standardAsr)
    }

    func testPrayerTimesNightTimingsCalculation() {
        let times = PrayerTimes(
            fajr: "05:00",
            sunrise: "06:30",
            dhuhr: "12:30",
            asr: "15:45",
            maghrib: "19:00",
            isha: "20:30"
        )

        let calendar = Calendar.current
        let evening = calendar.date(from: DateComponents(year: 2026, month: 5, day: 1, hour: 21, minute: 0))!
        let night = times.calculateNightTimings(for: evening)

        XCTAssertNotNil(night)
        // Maghrib 19:00 -> Fajr 05:00 is 10 hours; midpoint = 00:00, last third = 01:40
        XCTAssertEqual(night?.formattedMidnight, "12:00 AM")
        XCTAssertEqual(night?.formattedTahajjud, "1:40 AM")
        XCTAssertEqual(night?.isTahajjudActiveNow, false)

        let lateNight = calendar.date(from: DateComponents(year: 2026, month: 5, day: 2, hour: 2, minute: 30))!
        let activeNight = times.calculateNightTimings(for: lateNight)
        XCTAssertEqual(activeNight?.isTahajjudActiveNow, true)
    }

    func testSurahMetadataContainsAll114Surahs() {
        XCTAssertEqual(SurahMetadata.info.count, 114)
        XCTAssertEqual(SurahMetadata.info[1]?.englishName, "Al-Fatihah")
        XCTAssertEqual(SurahMetadata.info[1]?.totalAyahs, 7)
        XCTAssertEqual(SurahMetadata.info[114]?.totalAyahs, 6)
    }

    func testHijriCalendarManagerHas12MonthsInEnglishAndArabic() {
        let manager = HijriCalendarManager.shared
        XCTAssertEqual(manager.hijriMonthNamesEn.count, 12)
        XCTAssertEqual(manager.hijriMonthNamesAr.count, 12)
        XCTAssertEqual(manager.hijriMonthNamesEn[8], "Ramadan")
    }

    func testInvalidSurahBoundsAreRejectedSafely() async {
        XCTAssertNil(Reciter.alafasy.surahURL(surahId: 0))
        XCTAssertNil(Reciter.alafasy.surahURL(surahId: 115))
        XCTAssertNil(Reciter.alafasy.ayahURL(surahId: 0, ayahNumber: 1))
        XCTAssertNil(Reciter.alafasy.ayahURL(surahId: 1, ayahNumber: 0))

        VoiceDownloadManager.shared.downloadReciterSurah(reciter: .alafasy, surahId: 0)
        VoiceDownloadManager.shared.downloadTranslationSurah(voice: .ibrahimWalk, surahId: 115)
        XCTAssertFalse(VoiceDownloadManager.shared.activeDownloads.contains("reciter_alafasy_0"))
        XCTAssertFalse(VoiceDownloadManager.shared.activeDownloads.contains("translation_ibrahimWalk_115"))

        let quranManager = QuranManager()
        await quranManager.fetchVerses(for: 0)
        XCTAssertTrue(quranManager.verses.isEmpty)
        XCTAssertFalse(quranManager.isLoading)
    }

    func testBookmarkLookupDoesNotDeadlock() {
        _ = QuranStorageManager.shared.isBookmarked(surahId: 999, ayahNumber: 999)
    }
}
