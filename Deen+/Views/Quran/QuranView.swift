/**
 * [INPUT]: depends on SwiftUI, RecitationPlayer, RecentlyReadManager, SurahMetadata, JuzMetadata, SurahNames, DeenColor, DeenType
 * [OUTPUT]: exports QuranView, QuranBrowseMode, and QuranRevelationFilter
 * [POS]: Quran browser tab under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

enum QuranBrowseMode: String, CaseIterable, Identifiable {
    case surah = "Surahs"
    case juz = "Juz (30)"

    var id: String { rawValue }
}

enum QuranRevelationFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case meccan = "Meccan"
    case medinan = "Medinan"

    var id: String { rawValue }
}

struct QuranView: View {

    @ObservedObject private var recitationPlayer = RecitationPlayer.shared
    @State private var recent: RecentlyRead?
    @State private var searchText = ""
    @State private var browseMode: QuranBrowseMode = .surah
    @State private var selectedFilter: QuranRevelationFilter = .all

    private var filteredSurahs: [Int] {
        (1...114).filter { number in
            let metadata = SurahMetadata.get(number)
            let arabic = SurahNames.name(for: number)

            if selectedFilter == .meccan && metadata.revelationPlace.lowercased() != "makkah" && metadata.revelationPlace.lowercased() != "meccan" {
                return false
            }
            if selectedFilter == .medinan && metadata.revelationPlace.lowercased() != "madinah" && metadata.revelationPlace.lowercased() != "medinan" {
                return false
            }

            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if q.isEmpty { return true }

            return metadata.englishName.lowercased().contains(q) ||
                arabic.contains(q) ||
                "\(number)".contains(q)
        }
    }

    private var filteredJuz: [JuzInfo] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return JuzMetadata.allJuz }
        return JuzMetadata.allJuz.filter {
            $0.englishTitle.lowercased().contains(q) ||
            $0.arabicName.contains(q) ||
            "\($0.id)".contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        if let recent, searchText.isEmpty {
                            NavigationLink {
                                SurahReaderView(
                                    surah: recent.surah,
                                    arabicName: SurahNames.name(for: recent.surah),
                                    resumeVerse: recent.verse
                                )
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Continue Reading")
                                            .font(DeenType.label(.bold))
                                            .foregroundStyle(DeenColor.terracotta)
                                        Text("\(recent.surahName), Ayah \(recent.verse)")
                                            .font(DeenType.heading(.bold))
                                            .foregroundStyle(DeenColor.ink)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(DeenType.body(.bold))
                                        .foregroundStyle(DeenColor.terracotta)
                                }
                                .padding(16)
                                .background(DeenColor.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }

                        Picker("Browse Mode", selection: $browseMode) {
                            ForEach(QuranBrowseMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)

                        if browseMode == .surah {
                            Picker("Revelation Filter", selection: $selectedFilter) {
                                ForEach(QuranRevelationFilter.allCases) { filter in
                                    Text(filter.rawValue).tag(filter)
                                }
                            }
                            .pickerStyle(.segmented)

                            if filteredSurahs.isEmpty {
                                Text("No Surahs Found")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.ink)
                                    .frame(maxWidth: .infinity)
                                    .padding(24)
                                    .background(DeenColor.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            } else {
                                LazyVStack(spacing: 8) {
                                    ForEach(filteredSurahs, id: \.self) { number in
                                        let arabic = SurahNames.name(for: number)
                                        let metadata = SurahMetadata.get(number)

                                        NavigationLink {
                                            SurahReaderView(surah: number, arabicName: arabic)
                                        } label: {
                                            HStack(spacing: 12) {
                                                Text("\(number)")
                                                    .font(DeenType.body(.bold))
                                                    .foregroundStyle(DeenColor.terracotta)
                                                    .frame(width: 34, alignment: .leading)

                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(metadata.englishName)
                                                        .font(DeenType.body(.bold))
                                                        .foregroundStyle(DeenColor.ink)

                                                    Text("\(metadata.revelationPlace), \(metadata.totalAyahs) Ayahs")
                                                        .font(DeenType.label(.regular))
                                                        .foregroundStyle(DeenColor.ink)
                                                }

                                                Spacer()

                                                Text(arabic)
                                                    .font(DeenType.arabic(22))
                                                    .foregroundStyle(DeenColor.terracotta)
                                            }
                                            .padding(16)
                                            .background(DeenColor.surface)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        } else {
                            if filteredJuz.isEmpty {
                                Text("No Juz Found")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.ink)
                                    .frame(maxWidth: .infinity)
                                    .padding(24)
                                    .background(DeenColor.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            } else {
                                LazyVStack(spacing: 8) {
                                    ForEach(filteredJuz) { juz in
                                        NavigationLink {
                                            SurahReaderView(
                                                surah: juz.startSurah,
                                                arabicName: SurahNames.name(for: juz.startSurah),
                                                resumeVerse: juz.startAyah
                                            )
                                        } label: {
                                            HStack(spacing: 12) {
                                                Text("\(juz.id)")
                                                    .font(DeenType.body(.bold))
                                                    .foregroundStyle(DeenColor.terracotta)
                                                    .frame(width: 34, alignment: .leading)

                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text("Juz \(juz.id)")
                                                        .font(DeenType.body(.bold))
                                                        .foregroundStyle(DeenColor.ink)

                                                    Text(juz.englishTitle)
                                                        .font(DeenType.label(.regular))
                                                        .foregroundStyle(DeenColor.ink)
                                                }

                                                Spacer()

                                                Text(juz.arabicName)
                                                    .font(DeenType.arabic(20))
                                                    .foregroundStyle(DeenColor.terracotta)
                                            }
                                            .padding(16)
                                            .background(DeenColor.surface)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, recitationPlayer.currentSurahId != nil && recitationPlayer.currentAyahNumber != nil ? 90 : 24)
                }
                .background(DeenColor.canvas.ignoresSafeArea())
                .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: browseMode == .surah ? "Search surah name or number" : "Search juz number or title")

                QuranNowPlayingBar()
                    .padding(.bottom, 8)
            }
            .navigationTitle("Quran")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        NavigationLink {
                            DownloadsView()
                        } label: {
                            Image(systemName: "arrow.down.circle")
                                .foregroundStyle(DeenColor.terracotta)
                        }

                        NavigationLink {
                            BookmarksView()
                        } label: {
                            Image(systemName: "bookmark")
                                .foregroundStyle(DeenColor.terracotta)
                        }
                    }
                }
            }
            .onAppear {
                recent = RecentlyReadManager.shared.load()
            }
        }
    }
}
