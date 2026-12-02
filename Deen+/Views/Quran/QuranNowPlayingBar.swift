/**
 * [INPUT]: depends on SwiftUI, RecitationPlayer, SurahMetadata, SurahNames, DeenColor, DeenType
 * [OUTPUT]: exports QuranNowPlayingBar and QuranNowPlayingFullSheet
 * [POS]: compact reader now-playing bar and expanded player sheet under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct QuranNowPlayingBar: View {
    @ObservedObject var player: RecitationPlayer = .shared
    var onAyahTap: ((Int) -> Void)? = nil

    @State private var showFullSheet = false

    private var hasActiveSurah: Bool {
        player.currentSurahId != nil
    }

    var body: some View {
        if hasActiveSurah, let surahId = player.currentSurahId {
            let metadata = SurahMetadata.get(surahId)
            let ayah = player.currentAyahNumber ?? 1
            let total = max(1, player.totalAyahsForCurrentSurah > 0 ? player.totalAyahsForCurrentSurah : metadata.totalAyahs)

            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    Button {
                        if let onAyahTap {
                            onAyahTap(ayah)
                        } else {
                            showFullSheet = true
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: player.isPlaying ? "waveform" : "pause.fill")
                                .font(DeenType.heading(.bold))
                                .foregroundStyle(DeenColor.terracotta)
                                .frame(width: 32, height: 32)
                                .background(DeenColor.canvas)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(metadata.englishName) · Ayah \(ayah) of \(total)")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.ink)
                                    .lineLimit(1)

                                Text(player.activeReciter.shortName)
                                    .font(DeenType.label(.regular))
                                    .foregroundStyle(DeenColor.terracotta)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    HStack(spacing: 6) {
                        Button {
                            player.previousAyah()
                        } label: {
                            Image(systemName: "backward.fill")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.ink)
                                .frame(width: 36, height: 36)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Previous Ayah")

                        Button {
                            if player.isPlaying {
                                player.pause()
                            } else {
                                player.resume()
                            }
                        } label: {
                            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.onTerracotta)
                                .frame(width: 40, height: 36)
                                .background(DeenColor.terracotta)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(player.isPlaying ? "Pause recitation" : "Resume recitation")

                        Button {
                            player.nextAyah()
                        } label: {
                            Image(systemName: "forward.fill")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.ink)
                                .frame(width: 36, height: 36)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Next Ayah")

                        Button {
                            showFullSheet = true
                        } label: {
                            Image(systemName: "chevron.up")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.ink)
                                .frame(width: 32, height: 36)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Expand player")
                    }
                }

                ProgressView(value: Double(ayah), total: Double(total))
                    .tint(DeenColor.terracotta)
            }
            .padding(14)
            .background(DeenColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .sheet(isPresented: $showFullSheet) {
                QuranNowPlayingFullSheet(player: player, onJumpToAyah: onAyahTap)
            }
        }
    }
}

struct QuranNowPlayingFullSheet: View {
    @ObservedObject var player: RecitationPlayer = .shared
    var onJumpToAyah: ((Int) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss

    private let speedOptions: [Float] = [0.75, 1.0, 1.25, 1.5]
    private let repeatOptions: [Int] = [1, 2, 3, 5]
    private let sleepOptions: [Int] = [0, 15, 30, 60]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                if let surahId = player.currentSurahId {
                    let metadata = SurahMetadata.get(surahId)
                    let arabicName = SurahNames.name(for: surahId)
                    let currentAyah = player.currentAyahNumber ?? 1
                    let totalAyahs = max(1, player.totalAyahsForCurrentSurah > 0 ? player.totalAyahsForCurrentSurah : metadata.totalAyahs)

                    VStack(spacing: 20) {
                        VStack(spacing: 8) {
                            Text(arabicName)
                                .font(DeenType.arabic(36))
                                .foregroundStyle(DeenColor.terracotta)

                            Text(metadata.englishName)
                                .font(DeenType.display(.bold))
                                .foregroundStyle(DeenColor.ink)

                            Text("Ayah \(currentAyah) of \(totalAyahs) · \(player.activeReciter.displayName)")
                                .font(DeenType.label(.regular))
                                .foregroundStyle(DeenColor.ink)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(20)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(spacing: 12) {
                            ProgressView(value: Double(currentAyah), total: Double(totalAyahs))
                                .tint(DeenColor.terracotta)

                            HStack(spacing: 16) {
                                Button {
                                    player.previousAyah()
                                } label: {
                                    Image(systemName: "backward.fill")
                                        .font(DeenType.heading(.bold))
                                        .foregroundStyle(DeenColor.ink)
                                        .frame(width: 52, height: 52)
                                        .background(DeenColor.surface)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)

                                Button {
                                    if player.isPlaying {
                                        player.pause()
                                    } else {
                                        player.resume()
                                    }
                                } label: {
                                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                        .font(DeenType.heading(.bold))
                                        .foregroundStyle(DeenColor.onTerracotta)
                                        .frame(width: 72, height: 52)
                                        .background(DeenColor.terracotta)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)

                                Button {
                                    player.nextAyah()
                                } label: {
                                    Image(systemName: "forward.fill")
                                        .font(DeenType.heading(.bold))
                                        .foregroundStyle(DeenColor.ink)
                                        .frame(width: 52, height: 52)
                                        .background(DeenColor.surface)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            Text("RECITER")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.terracotta)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(Reciter.allCases) { reciter in
                                        let selected = player.activeReciter == reciter
                                        Button {
                                            player.setReciter(reciter)
                                        } label: {
                                            Text(reciter.shortName)
                                                .font(DeenType.label(.bold))
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 10)
                                                .background(selected ? DeenColor.terracotta : DeenColor.canvas)
                                                .foregroundStyle(selected ? DeenColor.onTerracotta : DeenColor.ink)
                                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }

                            Text("SPEED")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.terracotta)

                            HStack(spacing: 8) {
                                ForEach(speedOptions, id: \.self) { speed in
                                    let selected = abs(player.playbackSpeed - speed) < 0.01
                                    Button {
                                        player.setPlaybackSpeed(speed)
                                    } label: {
                                        Text(speed == 1.0 ? "1x" : "\(speed, specifier: "%.2g")x")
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

                            Text("REPEAT")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.terracotta)

                            HStack(spacing: 8) {
                                ForEach(repeatOptions, id: \.self) { count in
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

                            Text("SLEEP TIMER")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.terracotta)

                            HStack(spacing: 8) {
                                ForEach(sleepOptions, id: \.self) { mins in
                                    let selected = player.sleepTimerRemainingMinutes == mins
                                    Button {
                                        player.setSleepTimer(minutes: mins)
                                    } label: {
                                        Text(mins == 0 ? "Off" : "\(mins)m")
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
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        HStack(spacing: 12) {
                            if let onJumpToAyah {
                                Button {
                                    onJumpToAyah(currentAyah)
                                    dismiss()
                                } label: {
                                    Text("Jump to Ayah \(currentAyah)")
                                        .font(DeenType.body(.bold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(DeenColor.surface)
                                        .foregroundStyle(DeenColor.ink)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }

                            Button {
                                player.stop()
                                dismiss()
                            } label: {
                                Text("Stop Audio")
                                    .font(DeenType.body(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(DeenColor.terracotta)
                                    .foregroundStyle(DeenColor.onTerracotta)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                } else {
                    Text("No active recitation")
                        .font(DeenType.body(.regular))
                        .foregroundStyle(DeenColor.ink)
                        .padding(32)
                }
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationTitle("Now Playing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(DeenColor.terracotta)
                }
            }
        }
    }
}
