/**
 * [INPUT]: depends on SwiftUI, UIKit, QuranVerse, RecitationPlayer, TranslationNarrator, QuranStorageManager, DeenColor, DeenType
 * [OUTPUT]: exports VerseRow and ActivityView
 * [POS]: single ayah display and audio/bookmark/share controls inside SurahReaderView under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
import UIKit

struct VerseRow: View {
    let verse: QuranVerse
    let arabicSize: CGFloat
    var translationSize: CGFloat = 16
    let showTranslation: Bool
    let highlighted: Bool

    @ObservedObject private var recitationPlayer = RecitationPlayer.shared
    @ObservedObject private var translationNarrator = TranslationNarrator.shared

    @State private var isBookmarked = false
    @State private var showShareSheet = false
    @State private var shareText = ""
    @State private var copiedFeedback = false

    private var ayahNumber: Int {
        verse.ayah
    }

    private var surahNumber: Int {
        verse.surah
    }

    private var isPlayingArabic: Bool {
        recitationPlayer.isPlayingAyah(surahId: surahNumber, ayahNumber: ayahNumber)
    }

    private var isPlayingTranslation: Bool {
        translationNarrator.isSpeaking(surah: surahNumber, ayah: ayahNumber)
    }

    private var cardBackground: Color {
        (highlighted || isPlayingArabic || isPlayingTranslation) ? DeenColor.surface : DeenColor.canvas
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Text("\(ayahNumber)")
                    .font(DeenType.label(.bold))
                    .foregroundStyle(isPlayingArabic || highlighted ? DeenColor.onTerracotta : DeenColor.terracotta)
                    .frame(width: 32, height: 32)
                    .background(isPlayingArabic || highlighted ? DeenColor.terracotta : DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Spacer()

                if copiedFeedback {
                    Text("Copied")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                }

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if translationNarrator.isPlaying {
                        translationNarrator.stop()
                    }
                    recitationPlayer.togglePlayAyah(surahId: surahNumber, ayahNumber: ayahNumber)
                } label: {
                    Image(systemName: isPlayingArabic ? "pause.fill" : "play.fill")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(isPlayingArabic ? DeenColor.onTerracotta : DeenColor.terracotta)
                        .frame(width: 36, height: 32)
                        .background(isPlayingArabic ? DeenColor.terracotta : DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPlayingArabic ? "Pause ayah \(ayahNumber)" : "Play ayah \(ayahNumber)")

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if recitationPlayer.isPlaying {
                        recitationPlayer.pause()
                    }
                    translationNarrator.togglePlay(surah: surahNumber, ayah: ayahNumber, text: verse.translation)
                } label: {
                    Image(systemName: isPlayingTranslation ? "stop.fill" : "speaker.wave.2")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(isPlayingTranslation ? DeenColor.onTerracotta : DeenColor.ink)
                        .frame(width: 36, height: 32)
                        .background(isPlayingTranslation ? DeenColor.terracotta : DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPlayingTranslation ? "Stop translation audio" : "Play translation audio")

                Button {
                    toggleBookmark()
                } label: {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(isBookmarked ? DeenColor.terracotta : DeenColor.ink)
                        .frame(width: 36, height: 32)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isBookmarked ? "Remove bookmark" : "Bookmark ayah")
            }

            Text(verse.arabic)
                .font(DeenType.arabic(arabicSize))
                .foregroundStyle(DeenColor.ink)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .lineSpacing(12)

            if showTranslation, !verse.translation.isEmpty {
                Text(verse.translation)
                    .font(DeenType.body(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineSpacing(4)
            }
        }
        .padding(16)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .onAppear {
            isBookmarked = QuranStorageManager.shared.isBookmarked(surahId: surahNumber, ayahNumber: ayahNumber)
        }
        .contextMenu {
            contextMenuItems
        }
        .sheet(isPresented: $showShareSheet) {
            ActivityView(activityItems: [shareText])
        }
    }

    @ViewBuilder
    private var contextMenuItems: some View {
        Button {
            if translationNarrator.isPlaying {
                translationNarrator.stop()
            }
            recitationPlayer.togglePlayAyah(surahId: surahNumber, ayahNumber: ayahNumber)
        } label: {
            Label(isPlayingArabic ? "Pause Arabic" : "Play Arabic", systemImage: isPlayingArabic ? "pause.fill" : "play.fill")
        }

        Button {
            if recitationPlayer.isPlaying {
                recitationPlayer.pause()
            }
            translationNarrator.togglePlay(surah: surahNumber, ayah: ayahNumber, text: verse.translation)
        } label: {
            Label(isPlayingTranslation ? "Stop Translation" : "Listen to Translation", systemImage: "speaker.wave.2")
        }

        Button {
            toggleBookmark()
        } label: {
            Label(isBookmarked ? "Remove Bookmark" : "Bookmark Ayah", systemImage: isBookmarked ? "bookmark.slash" : "bookmark")
        }

        Button {
            copyVerse()
        } label: {
            Label("Copy Ayah", systemImage: "doc.on.doc")
        }

        Button {
            shareVerse()
        } label: {
            Label("Share Ayah", systemImage: "square.and.arrow.up")
        }
    }

    private func toggleBookmark() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if isBookmarked {
            QuranStorageManager.shared.removeBookmark(surahId: surahNumber, ayahNumber: ayahNumber)
            isBookmarked = false
        } else {
            QuranStorageManager.shared.saveBookmark(verse)
            isBookmarked = true
        }
    }

    private func copyVerse() {
        let name = verse.surahName ?? "Surah \(surahNumber)"
        let formatted = "\(verse.arabic)\n\n\(verse.translation)\n(\(name) \(verse.verseKey))"
        UIPasteboard.general.string = formatted
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        copiedFeedback = true
    }

    private func shareVerse() {
        let name = verse.surahName ?? "Surah \(surahNumber)"
        shareText = "\(verse.arabic)\n\n\(verse.translation)\n(\(name) \(verse.verseKey))"
        showShareSheet = true
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
