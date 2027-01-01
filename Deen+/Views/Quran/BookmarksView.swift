/**
 * [INPUT]: depends on SwiftUI, QuranStorageManager, SurahNames, DeenColor, DeenType
 * [OUTPUT]: exports BookmarksView
 * [POS]: bookmarked verses list under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct BookmarksView: View {

    @State private var bookmarks: [QuranVerse] = []

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 10) {
                if bookmarks.isEmpty {
                    VStack(spacing: 10) {
                        Text("No Bookmarks Yet")
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.ink)
                        Text("Bookmark an Ayah while reading to save it here.")
                            .font(DeenType.body(.regular))
                            .foregroundStyle(DeenColor.ink)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                } else {
                    ForEach(bookmarks) { verse in
                        let surahNum = verse.surah
                        let arabic = SurahNames.name(for: surahNum)
                        let ayahNum = parseAyahNumber(from: verse.verseKey)

                        HStack(alignment: .top, spacing: 12) {
                            NavigationLink {
                                SurahReaderView(
                                    surah: surahNum,
                                    arabicName: arabic,
                                    highlightVerse: ayahNum,
                                    resumeVerse: ayahNum
                                )
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(verse.surahName ?? "Surah \(surahNum)")
                                            .font(DeenType.body(.bold))
                                            .foregroundStyle(DeenColor.ink)
                                        Spacer()
                                        Text(verse.verseKey)
                                            .font(DeenType.label(.bold))
                                            .foregroundStyle(DeenColor.terracotta)
                                    }

                                    Text(verse.translation)
                                        .font(DeenType.label(.regular))
                                        .foregroundStyle(DeenColor.ink)
                                        .lineLimit(2)
                                }
                            }
                            .buttonStyle(.plain)

                            Button {
                                QuranStorageManager.shared.removeBookmark(surahId: surahNum, ayahNumber: ayahNum)
                                loadBookmarks()
                            } label: {
                                Image(systemName: "trash")
                                    .font(DeenType.body(.regular))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Delete bookmark")
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .navigationTitle("Bookmarks")
        .onAppear {
            loadBookmarks()
        }
    }

    private func loadBookmarks() {
        bookmarks = QuranStorageManager.shared.loadBookmarks()
    }

    private func parseAyahNumber(from verseKey: String) -> Int {
        let parts = verseKey.split(separator: ":")
        if parts.count == 2 {
            return Int(parts[1]) ?? 1
        }
        return 1
    }
}
