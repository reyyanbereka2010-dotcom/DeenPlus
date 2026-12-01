/**
 * [INPUT]: depends on SwiftUI, DuaManager, DeenColor, DeenType
 * [OUTPUT]: exports DailyDuasView and DuaCardRow
 * [POS]: supplications tab under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct DailyDuasView: View {

    @ObservedObject private var duaManager = DuaManager.shared
    @State private var selectedCategory: DuaCategory = .all
    @State private var searchText: String = ""
    @State private var showResetAlert: Bool = false
    @AppStorage("saved_dua_counts_v1") private var rawDuaCounts: String = "{}"
    @AppStorage("saved_favorite_duas_v1") private var rawFavorites: String = "[]"

    private var duaCounts: [String: Int] {
        guard let data = rawDuaCounts.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return [:]
        }
        return dict
    }

    private var favoriteIds: Set<String> {
        guard let data = rawFavorites.data(using: .utf8),
              let array = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return Set(array)
    }

    private func toggleFavorite(_ id: String) {
        var current = favoriteIds
        if current.contains(id) {
            current.remove(id)
        } else {
            current.insert(id)
        }
        if let encoded = try? JSONEncoder().encode(Array(current)),
           let str = String(data: encoded, encoding: .utf8) {
            rawFavorites = str
        }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    private func setDuaCount(_ count: Int, for id: String) {
        var current = duaCounts
        current[id] = count
        if let encoded = try? JSONEncoder().encode(current),
           let str = String(data: encoded, encoding: .utf8) {
            rawDuaCounts = str
        }
    }

    private func resetAllCounts() {
        rawDuaCounts = "{}"
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    private func filteredDuas(favorites: Set<String>) -> [DuaItem] {
        duaManager.duas.filter { dua in
            if selectedCategory == .favorites {
                guard favorites.contains(dua.id) else { return false }
            } else if selectedCategory != .all && dua.category != selectedCategory {
                return false
            }

            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if q.isEmpty { return true }
            return dua.title.lowercased().contains(q) ||
                dua.transliteration.lowercased().contains(q) ||
                dua.translation.lowercased().contains(q) ||
                dua.arabic.contains(q) ||
                dua.reference.lowercased().contains(q)
        }
    }

    var body: some View {
        let cachedFavorites = favoriteIds
        let cachedCounts = duaCounts
        let items = filteredDuas(favorites: cachedFavorites)

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(DuaCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    .pickerStyle(.segmented)

                    if items.isEmpty {
                        VStack(spacing: 10) {
                            Text(selectedCategory == .favorites ? "No Saved Duas" : "No Duas Found")
                                .font(DeenType.heading(.bold))
                                .foregroundStyle(DeenColor.ink)
                            Text(selectedCategory == .favorites ? "Star a dua to save it here." : "No matching supplications.")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(24)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    } else {
                        ForEach(items) { dua in
                            DuaCardRow(
                                dua: dua,
                                count: cachedCounts[dua.id] ?? 0,
                                isFavorited: cachedFavorites.contains(dua.id),
                                onToggleFavorite: { toggleFavorite(dua.id) },
                                onIncrement: {
                                    let cur = duaCounts[dua.id] ?? 0
                                    if cur < dua.targetCount {
                                        let next = cur + 1
                                        setDuaCount(next, for: dua.id)
                                        #if canImport(UIKit)
                                        if next >= dua.targetCount {
                                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                                        } else {
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        }
                                        #endif
                                    }
                                },
                                onReset: {
                                    setDuaCount(0, for: dua.id)
                                }
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .searchable(text: $searchText, prompt: "Search supplications")
            .navigationTitle("Daily Duas")
            .refreshable {
                await duaManager.syncOnlineDuas()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Sync Duas Online") {
                            Task {
                                await duaManager.syncOnlineDuas()
                            }
                        }
                        Button("Reset All Counts", role: .destructive) {
                            showResetAlert = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(DeenColor.terracotta)
                    }
                }
            }
            .alert("Reset All Counts?", isPresented: $showResetAlert) {
                Button("Reset All", role: .destructive) {
                    resetAllCounts()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

struct DuaCardRow: View {
    let dua: DuaItem
    let count: Int
    let isFavorited: Bool
    let onToggleFavorite: () -> Void
    let onIncrement: () -> Void
    let onReset: () -> Void

    private var isCompleted: Bool {
        count >= dua.targetCount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(dua.title)
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                Spacer()

                Button(action: onToggleFavorite) {
                    Image(systemName: isFavorited ? "star.fill" : "star")
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(isFavorited ? DeenColor.terracotta : DeenColor.ink)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isFavorited ? "Remove from favorites" : "Add to favorites")
            }

            Text(dua.arabic)
                .font(DeenType.arabic(22))
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .foregroundStyle(DeenColor.terracotta)

            Text(dua.transliteration)
                .font(DeenType.body(.regular))
                .foregroundStyle(DeenColor.ink)

            Text(dua.translation)
                .font(DeenType.body(.regular))
                .foregroundStyle(DeenColor.ink)

            HStack(spacing: 12) {
                Button(action: onIncrement) {
                    Text(isCompleted ? "Completed" : "Count: \(count)/\(dua.targetCount)")
                        .font(DeenType.label(.bold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(isCompleted ? DeenColor.terracotta : DeenColor.canvas)
                        .foregroundStyle(isCompleted ? DeenColor.onTerracotta : DeenColor.terracotta)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)

                if count > 0 {
                    Button("Reset", action: onReset)
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.ink)
                        .buttonStyle(.plain)
                }

                Spacer()

                Text(dua.reference)
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)
            }
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
