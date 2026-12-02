/**
 * [INPUT]: depends on SwiftUI, UIKit, QuranManager, RecitationPlayer, TranslationNarrator, QuranStorageManager, RecentlyReadManager, SurahMetadata, SurahNames, SurahHeader, VerseRow, QuranToolbar, QuranNowPlayingBar, AyahPositionPreferenceKey, DeenColor, DeenType
 * [OUTPUT]: exports SurahReaderView
 * [POS]: main Quran reading workspace for one Surah under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct SurahReaderView: View {
    let surah: Int
    var surahName: String? = nil
    var arabicName: String? = nil
    var highlightVerse: Int? = nil
    var resumeVerse: Int? = nil
    var initialVerse: Int? = nil

    @StateObject private var manager = QuranManager()
    @ObservedObject private var recitationPlayer = RecitationPlayer.shared
    @ObservedObject private var translationNarrator = TranslationNarrator.shared

    @AppStorage("quranArabicSize") private var arabicSize: Double = 30
    @AppStorage("quranShowTranslation") private var showTranslation: Bool = true
    @AppStorage("quranKeepScreenAwake") private var keepScreenAwake: Bool = true

    @State private var showTypographyToolbar = false
    @State private var showJumpSheet = false
    @State private var showAudioSettings = false
    @State private var isDownloading = false
    @State private var isDownloaded = false
    @State private var visibleAyah: Int = 1
    @State private var activeHighlightAyah: Int? = nil
    @State private var jumpInputText = ""

    private var metadata: SurahInfo {
        SurahMetadata.get(surah)
    }

    private var resolvedName: String {
        if let surahName, !surahName.isEmpty {
            return surahName
        }
        return metadata.englishName
    }

    private var resolvedArabicName: String {
        if let arabicName, !arabicName.isEmpty {
            return arabicName
        }
        return SurahNames.name(for: surah)
    }

    private var targetInitialAyah: Int? {
        highlightVerse ?? resumeVerse ?? initialVerse
    }

    private var isPlayingThisSurah: Bool {
        recitationPlayer.isPlayingSurah(surahId: surah)
    }

    private var arabicSizeBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(arabicSize) },
            set: { arabicSize = Double($0) }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            if showTypographyToolbar {
                QuranToolbar(
                    arabicSize: arabicSizeBinding,
                    showTranslation: $showTranslation
                )
            }

            contentView

            QuranNowPlayingBar(player: recitationPlayer) { ayah in
                activeHighlightAyah = ayah
            }
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .navigationTitle(resolvedName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    if translationNarrator.isPlaying {
                        translationNarrator.stop()
                    }
                    let start = isPlayingThisSurah ? (recitationPlayer.currentAyahNumber ?? visibleAyah) : visibleAyah
                    let total = max(manager.verses.count, metadata.totalAyahs)
                    recitationPlayer.togglePlay(for: surah, startAyah: start, totalAyahs: total)
                } label: {
                    Image(systemName: isPlayingThisSurah ? "pause.fill" : "play.fill")
                        .foregroundStyle(DeenColor.terracotta)
                }
                .accessibilityLabel(isPlayingThisSurah ? "Pause recitation" : "Play Surah")

                Button {
                    showTypographyToolbar.toggle()
                } label: {
                    Image(systemName: "textformat.size")
                        .foregroundStyle(showTypographyToolbar ? DeenColor.terracotta : DeenColor.ink)
                }
                .accessibilityLabel("Text size options")

                Button {
                    showJumpSheet = true
                } label: {
                    Image(systemName: "arrow.down.to.line")
                        .foregroundStyle(DeenColor.ink)
                }
                .accessibilityLabel("Jump to Ayah")

                Menu {
                    Button {
                        showAudioSettings = true
                    } label: {
                        Label("Audio & Voices", systemImage: "speaker.wave.2")
                    }

                    Button {
                        Task {
                            await downloadCurrentSurah()
                        }
                    } label: {
                        Label(
                            isDownloaded ? "Downloaded for Offline" : "Download Surah",
                            systemImage: isDownloaded ? "checkmark.circle" : "arrow.down.circle"
                        )
                    }
                    .disabled(isDownloaded || isDownloading || manager.verses.isEmpty)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(DeenColor.ink)
                }
            }
        }
        .task(id: surah) {
            isDownloaded = QuranStorageManager.shared.isSurahDownloaded(surah)
            activeHighlightAyah = targetInitialAyah
            await manager.fetchVerses(for: surah, surahName: resolvedName)
            isDownloaded = QuranStorageManager.shared.isSurahDownloaded(surah)
        }
        .onAppear {
            #if canImport(UIKit)
            UIApplication.shared.isIdleTimerDisabled = keepScreenAwake
            #endif
        }
        .onChange(of: keepScreenAwake) { _, newValue in
            #if canImport(UIKit)
            UIApplication.shared.isIdleTimerDisabled = newValue
            #endif
        }
        .onDisappear {
            #if canImport(UIKit)
            UIApplication.shared.isIdleTimerDisabled = false
            #endif
        }
        .sheet(isPresented: $showJumpSheet) {
            jumpToAyahSheet
        }
        .sheet(isPresented: $showAudioSettings) {
            NavigationStack {
                RecitationSettingsView()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") {
                                showAudioSettings = false
                            }
                            .foregroundStyle(DeenColor.terracotta)
                        }
                    }
            }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if manager.isLoading {
            VStack(spacing: 12) {
                ProgressView()
                    .tint(DeenColor.terracotta)
                Text("Loading Surah")
                    .font(DeenType.body(.regular))
                    .foregroundStyle(DeenColor.ink)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if manager.offlineError && manager.verses.isEmpty {
            VStack(spacing: 16) {
                Image(systemName: "wifi.slash")
                    .font(DeenType.display(.bold))
                    .foregroundStyle(DeenColor.terracotta)

                Text("Unable to Load Surah")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                Text("Check your internet connection or read a Surah you already saved offline.")
                    .font(DeenType.body(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Button {
                    Task {
                        await manager.fetchVerses(for: surah, surahName: resolvedName)
                    }
                } label: {
                    Text("Retry")
                        .font(DeenType.body(.bold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(DeenColor.terracotta)
                        .foregroundStyle(DeenColor.onTerracotta)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        SurahHeader(surah: surah, arabicName: resolvedArabicName)

                        ForEach(manager.verses) { verse in
                            let isHighlighted = activeHighlightAyah == verse.ayah
                            VerseRow(
                                verse: verse,
                                arabicSize: CGFloat(arabicSize),
                                showTranslation: showTranslation,
                                highlighted: isHighlighted
                            )
                            .id(verse.ayah)
                            .background(
                                GeometryReader { geo in
                                    Color.clear.preference(
                                        key: AyahPositionPreferenceKey.self,
                                        value: [verse.ayah: geo.frame(in: .named("surahScroll")).minY]
                                    )
                                }
                            )
                        }

                        surahFooterNavigation
                    }
                    .padding(16)
                }
                .coordinateSpace(name: "surahScroll")
                .onPreferenceChange(AyahPositionPreferenceKey.self) { positions in
                    updateVisibleAyah(from: positions)
                }
                .onChange(of: manager.verses.count) { _, count in
                    guard count > 0, let target = targetInitialAyah else { return }
                    proxy.scrollTo(target, anchor: .top)
                }
                .onChange(of: activeHighlightAyah) { _, target in
                    guard let target else { return }
                    proxy.scrollTo(target, anchor: .center)
                }
                .onChange(of: recitationPlayer.currentAyahNumber) { _, newAyah in
                    guard let newAyah, recitationPlayer.currentSurahId == surah else { return }
                    proxy.scrollTo(newAyah, anchor: .center)
                }
            }
        }
    }

    private var surahFooterNavigation: some View {
        HStack(spacing: 12) {
            if surah > 1 {
                let prevSurah = surah - 1
                let prevInfo = SurahMetadata.get(prevSurah)
                NavigationLink {
                    SurahReaderView(surah: prevSurah, surahName: prevInfo.englishName)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                        Text(prevInfo.englishName)
                            .lineLimit(1)
                    }
                    .font(DeenType.label(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 12)
                    .background(DeenColor.surface)
                    .foregroundStyle(DeenColor.ink)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            if surah < 114 {
                let nextSurah = surah + 1
                let nextInfo = SurahMetadata.get(nextSurah)
                NavigationLink {
                    SurahReaderView(surah: nextSurah, surahName: nextInfo.englishName)
                } label: {
                    HStack(spacing: 6) {
                        Text(nextInfo.englishName)
                            .lineLimit(1)
                        Image(systemName: "chevron.right")
                    }
                    .font(DeenType.label(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 12)
                    .background(DeenColor.terracotta)
                    .foregroundStyle(DeenColor.onTerracotta)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
    }

    private var jumpToAyahSheet: some View {
        let total = max(manager.verses.count, metadata.totalAyahs)

        return NavigationStack {
            VStack(spacing: 16) {
                HStack(spacing: 10) {
                    TextField("Enter ayah number (1 to \(total))", text: $jumpInputText)
                        .keyboardType(.numberPad)
                        .font(DeenType.body(.regular))
                        .padding(12)
                        .background(DeenColor.surface)
                        .foregroundStyle(DeenColor.ink)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Button {
                        if let parsed = Int(jumpInputText.trimmingCharacters(in: .whitespacesAndNewlines)),
                           (1...total).contains(parsed) {
                            activeHighlightAyah = parsed
                            showJumpSheet = false
                        }
                    } label: {
                        Text("Go")
                            .font(DeenType.body(.bold))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(DeenColor.terracotta)
                            .foregroundStyle(DeenColor.onTerracotta)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: 10)], spacing: 10) {
                        ForEach(1...total, id: \.self) { ayahNum in
                            Button {
                                activeHighlightAyah = ayahNum
                                showJumpSheet = false
                            } label: {
                                Text("\(ayahNum)")
                                    .font(DeenType.body(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(activeHighlightAyah == ayahNum ? DeenColor.terracotta : DeenColor.surface)
                                    .foregroundStyle(activeHighlightAyah == ayahNum ? DeenColor.onTerracotta : DeenColor.ink)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(16)
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationTitle("Jump to Ayah")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        showJumpSheet = false
                    }
                    .foregroundStyle(DeenColor.terracotta)
                }
            }
        }
    }

    private func updateVisibleAyah(from positions: [Int: CGFloat]) {
        let sorted = positions.sorted { $0.value < $1.value }
        if let nearest = sorted.first(where: { $0.value >= -40 }) ?? sorted.last {
            if visibleAyah != nearest.key {
                visibleAyah = nearest.key
                RecentlyReadManager.shared.save(
                    surah: surah,
                    surahName: resolvedName,
                    verse: nearest.key
                )
            }
        }
    }

    private func downloadCurrentSurah() async {
        guard !isDownloading else { return }
        isDownloading = true
        let success = await manager.downloadSurah(surah)
        isDownloading = false
        if success {
            isDownloaded = true
        }
    }
}
