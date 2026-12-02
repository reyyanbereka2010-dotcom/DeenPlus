/**
 * [INPUT]: depends on SwiftUI, QuranFileManager, SurahMetadata, SurahNames, DeenColor, DeenType
 * [OUTPUT]: exports DownloadsView
 * [POS]: offline Surah downloads manager under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct DownloadsView: View {

    @State private var downloadedSurahs: [DownloadedQuran] = []
    @State private var showDeleteAll = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                if downloadedSurahs.isEmpty {
                    Text("No downloaded Surahs yet.")
                        .font(DeenType.body(.regular))
                        .foregroundStyle(DeenColor.ink)
                        .frame(maxWidth: .infinity)
                        .padding(24)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                } else {
                    HStack {
                        Text("\(downloadedSurahs.count) downloaded")
                            .font(DeenType.label(.bold))
                            .foregroundStyle(DeenColor.ink)
                        Spacer()
                        Button("Delete All") {
                            showDeleteAll = true
                        }
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                        .buttonStyle(.plain)
                    }

                    ForEach(downloadedSurahs) { item in
                        let surahNumber = item.id
                        let arabic = SurahNames.name(for: surahNumber)
                        let metadata = SurahMetadata.get(surahNumber)

                        HStack(spacing: 12) {
                            NavigationLink {
                                SurahReaderView(surah: surahNumber, arabicName: arabic)
                            } label: {
                                HStack(spacing: 12) {
                                    Text("\(surahNumber)")
                                        .font(DeenType.body(.bold))
                                        .foregroundStyle(DeenColor.terracotta)
                                        .frame(width: 30, alignment: .leading)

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
                                        .font(DeenType.arabic(20))
                                        .foregroundStyle(DeenColor.terracotta)
                                }
                            }
                            .buttonStyle(.plain)

                            Button {
                                deleteSurah(id: surahNumber)
                            } label: {
                                Image(systemName: "trash")
                                    .font(DeenType.body(.regular))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Delete \(metadata.englishName)")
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
        .navigationTitle("Quran Downloads")
        .confirmationDialog("Delete all downloaded Surahs?", isPresented: $showDeleteAll, titleVisibility: .visible) {
            Button("Delete All", role: .destructive) {
                QuranFileManager.shared.deleteAll {
                    refreshDownloads()
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .onAppear {
            refreshDownloads()
        }
    }

    private func refreshDownloads() {
        downloadedSurahs = QuranFileManager.shared.getDownloadedSurahs()
    }

    private func deleteSurah(id: Int) {
        QuranFileManager.shared.deleteSurah(id: id)
        downloadedSurahs.removeAll { $0.id == id }
    }
}
