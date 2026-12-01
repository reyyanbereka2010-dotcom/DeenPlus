/**
 * [INPUT]: depends on SwiftUI, AVFoundation, RecitationPlayer, TranslationNarrator, VoiceDownloadManager, SurahMetadata, DeenColor, DeenType
 * [OUTPUT]: exports RecitationSettingsView
 * [POS]: audio reciter, translation narrator, playback, and offline download settings under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
import AVFoundation

struct RecitationSettingsView: View {
    @ObservedObject var player = RecitationPlayer.shared
    @ObservedObject var narrator = TranslationNarrator.shared
    @ObservedObject var downloadManager = VoiceDownloadManager.shared

    @AppStorage("quranContinuousAudio") private var continuousAudio: Bool = true

    @State private var samplePlayer: AVPlayer? = nil
    @State private var sampleObserver: Any? = nil
    @State private var playingSampleReciterId: String? = nil
    @State private var showSurahDownloads = false
    @State private var showDeleteAllAlert = false

    private let speeds: [Float] = [0.75, 1.0, 1.25, 1.5]
    private let repeats: [Int] = [1, 2, 3, 5]
    private let sleepTimers: [Int] = [0, 15, 30, 60]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                continuousPlaybackSection
                reciterSection
                translationVoiceSection
                playbackControlsSection
                offlineDownloadsSection
            }
            .padding(16)
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .navigationTitle("Audio & Voices")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            stopSample()
        }
        .alert("Delete All Downloaded Audio", isPresented: $showDeleteAllAlert) {
            Button("Delete All", role: .destructive) {
                downloadManager.deleteAllDownloadedVoices()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes all offline Quran recitations and translation audio files from this device.")
        }
    }

    // MARK: - Continuous Playback

    private var continuousPlaybackSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("PLAYBACK")

            Toggle(isOn: $continuousAudio) {
                Text("Continuous Recitation")
                    .font(DeenType.body(.bold))
                    .foregroundStyle(DeenColor.ink)
            }
            .tint(DeenColor.terracotta)
            .padding(16)
            .background(DeenColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - Arabic Reciters

    private var reciterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("ARABIC RECITER")

            VStack(spacing: 8) {
                ForEach(Reciter.allCases) { reciter in
                    let isSelected = player.activeReciter == reciter
                    let isSampling = playingSampleReciterId == reciter.id

                    HStack(spacing: 12) {
                        Button {
                            player.setReciter(reciter)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(DeenType.heading(.regular))
                                    .foregroundStyle(isSelected ? DeenColor.terracotta : DeenColor.ink)

                                Text(reciter.displayName)
                                    .font(DeenType.body(isSelected ? .bold : .regular))
                                    .foregroundStyle(DeenColor.ink)
                                    .multilineTextAlignment(.leading)

                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Button {
                            toggleSample(for: reciter)
                        } label: {
                            Image(systemName: isSampling ? "stop.fill" : "play.fill")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.onTerracotta)
                                .frame(width: 34, height: 34)
                                .background(DeenColor.terracotta)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isSampling ? "Stop sample for \(reciter.shortName)" : "Play sample for \(reciter.shortName)")
                    }
                    .padding(14)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    // MARK: - Translation Voices

    private var translationVoiceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("TRANSLATION VOICE")

            VStack(spacing: 8) {
                ForEach(TranslationVoice.allCases) { voice in
                    let isSelected = narrator.activeVoice == voice
                    let isPreviewingThis = narrator.isPreviewing && isSelected

                    HStack(spacing: 12) {
                        Button {
                            narrator.setVoice(voice)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(DeenType.heading(.regular))
                                    .foregroundStyle(isSelected ? DeenColor.terracotta : DeenColor.ink)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(voice.displayName)
                                        .font(DeenType.body(isSelected ? .bold : .regular))
                                        .foregroundStyle(DeenColor.ink)

                                    Text(voice.languageName)
                                        .font(DeenType.label(.regular))
                                        .foregroundStyle(DeenColor.terracotta)
                                }

                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Button {
                            if isPreviewingThis {
                                narrator.stop()
                            } else {
                                stopSample()
                                narrator.preview(voice: voice)
                            }
                        } label: {
                            Image(systemName: isPreviewingThis ? "stop.fill" : "speaker.wave.2.fill")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(isPreviewingThis ? DeenColor.onTerracotta : DeenColor.terracotta)
                                .frame(width: 34, height: 34)
                                .background(isPreviewingThis ? DeenColor.terracotta : DeenColor.canvas)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isPreviewingThis ? "Stop preview" : "Preview \(voice.shortName)")
                    }
                    .padding(14)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    // MARK: - Playback Controls

    private var playbackControlsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("AUDIO CONTROLS")

            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Speed")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.ink)

                    HStack(spacing: 8) {
                        ForEach(speeds, id: \.self) { speed in
                            let selected = abs(player.playbackSpeed - speed) < 0.01
                            Button {
                                player.setPlaybackSpeed(speed)
                            } label: {
                                Text(speedLabel(speed))
                                    .font(DeenType.label(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(selected ? DeenColor.terracotta : DeenColor.canvas)
                                    .foregroundStyle(selected ? DeenColor.onTerracotta : DeenColor.ink)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Repeat Ayah")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.ink)

                    HStack(spacing: 8) {
                        ForEach(repeats, id: \.self) { count in
                            let selected = player.repeatCount == count
                            Button {
                                player.setRepeatCount(count)
                            } label: {
                                Text("\(count)x")
                                    .font(DeenType.label(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(selected ? DeenColor.terracotta : DeenColor.canvas)
                                    .foregroundStyle(selected ? DeenColor.onTerracotta : DeenColor.ink)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Sleep Timer")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.ink)

                    HStack(spacing: 8) {
                        ForEach(sleepTimers, id: \.self) { minutes in
                            let selected = player.sleepTimerRemainingMinutes == minutes
                            Button {
                                player.setSleepTimer(minutes: minutes)
                            } label: {
                                Text(minutes == 0 ? "Off" : "\(minutes)m")
                                    .font(DeenType.label(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(selected ? DeenColor.terracotta : DeenColor.canvas)
                                    .foregroundStyle(selected ? DeenColor.onTerracotta : DeenColor.ink)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(16)
            .background(DeenColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - Offline Voice Downloads

    private var offlineDownloadsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("OFFLINE AUDIO")

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Storage Used")
                        .font(DeenType.body(.regular))
                        .foregroundStyle(DeenColor.ink)
                    Spacer()
                    Text(downloadManager.totalDiskUsageFormatted)
                        .font(DeenType.body(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                }

                if downloadManager.isBatchDownloading {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Downloading Surah \(downloadManager.batchCurrentSurah) of \(downloadManager.batchTotalSurahs)")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Button("Cancel") {
                                downloadManager.cancelBatchDownload()
                            }
                            .font(DeenType.label(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                            .buttonStyle(.plain)
                        }

                        ProgressView(value: downloadManager.batchProgress)
                            .tint(DeenColor.terracotta)
                    }
                } else {
                    Button {
                        downloadManager.startDownloadAll(reciter: player.activeReciter)
                    } label: {
                        Text("Download All Surahs (\(player.activeReciter.shortName))")
                            .font(DeenType.body(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(DeenColor.terracotta)
                            .foregroundStyle(DeenColor.onTerracotta)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 10) {
                    Button {
                        showSurahDownloads.toggle()
                    } label: {
                        Text(showSurahDownloads ? "Hide Surah List" : "Manage Surahs")
                            .font(DeenType.label(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(DeenColor.canvas)
                            .foregroundStyle(DeenColor.ink)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Button {
                        showDeleteAllAlert = true
                    } label: {
                        Text("Delete All")
                            .font(DeenType.label(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(DeenColor.canvas)
                            .foregroundStyle(DeenColor.terracotta)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                if showSurahDownloads {
                    LazyVStack(spacing: 8) {
                        ForEach(1...114, id: \.self) { surahId in
                            surahDownloadRow(surahId: surahId)
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .padding(16)
            .background(DeenColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func surahDownloadRow(surahId: Int) -> some View {
        let reciter = player.activeReciter
        let info = SurahMetadata.get(surahId)
        let key = "reciter_\(reciter.rawValue)_\(surahId)"
        let isDownloaded = downloadManager.isReciterSurahDownloaded(reciter: reciter, surahId: surahId)
        let isDownloading = downloadManager.isDownloading(key: key)

        return HStack(spacing: 12) {
            Text("\(surahId).")
                .font(DeenType.label(.bold))
                .foregroundStyle(DeenColor.terracotta)
                .frame(width: 32, alignment: .leading)

            Text(info.englishName)
                .font(DeenType.body(.regular))
                .foregroundStyle(DeenColor.ink)

            Spacer()

            if isDownloading {
                ProgressView()
                    .tint(DeenColor.terracotta)
            } else if isDownloaded {
                Button {
                    downloadManager.deleteReciterSurah(reciter: reciter, surahId: surahId)
                } label: {
                    Image(systemName: "trash")
                        .font(DeenType.body(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    downloadManager.downloadReciterSurah(reciter: reciter, surahId: surahId)
                } label: {
                    Image(systemName: "arrow.down.circle")
                        .font(DeenType.heading(.regular))
                        .foregroundStyle(DeenColor.terracotta)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(DeenColor.canvas)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    // MARK: - Helpers

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(DeenType.label(.bold))
            .foregroundStyle(DeenColor.terracotta)
    }

    private func speedLabel(_ speed: Float) -> String {
        if speed == 1.0 { return "1x" }
        if speed == 0.75 { return "0.75x" }
        if speed == 1.25 { return "1.25x" }
        return "1.5x"
    }

    private func toggleSample(for reciter: Reciter) {
        if playingSampleReciterId == reciter.id {
            stopSample()
            return
        }

        stopSample()
        narrator.stop()

        guard let url = reciter.ayahURL(surahId: 1, ayahNumber: 1) else {
            return
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio)
            try session.setActive(true)
        } catch {}

        let item = AVPlayerItem(url: url)
        let avPlayer = AVPlayer(playerItem: item)
        samplePlayer = avPlayer
        playingSampleReciterId = reciter.id

        sampleObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            Task { @MainActor in
                stopSample()
            }
        }

        avPlayer.play()
    }

    private func stopSample() {
        if let sampleObserver {
            NotificationCenter.default.removeObserver(sampleObserver)
            self.sampleObserver = nil
        }
        samplePlayer?.pause()
        samplePlayer = nil
        playingSampleReciterId = nil
    }
}
