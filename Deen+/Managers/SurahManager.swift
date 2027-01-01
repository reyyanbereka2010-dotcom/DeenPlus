//
//  SurahManager.swift
//  Deen+
//
//  Created by Reyyan Bereka on 7/16/26.
//

/**
 * [INPUT]: depends on Foundation, Combine, and SurahResponse
 * [OUTPUT]: exports SurahManager for fetching chapter metadata
 * [POS]: chapter metadata loader under Deen+/Managers/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import Foundation
import Combine

@MainActor
class SurahManager: ObservableObject {

    @Published var surahs: [Surah] = []
    @Published var isLoading = false

    func fetchSurahs() async {

        guard surahs.isEmpty else { return }

        isLoading = true

        let urlString = "https://api.quran.com/api/v4/chapters?language=en"

        guard let url = URL(string: urlString) else {
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 15.0

        do {

            let (data, response) = try await URLSession.shared.data(
                for: request
            )

            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                isLoading = false
                return
            }

            let responseObj = try JSONDecoder().decode(
                SurahResponse.self,
                from: data
            )

            self.surahs = responseObj.chapters

        } catch {
            #if DEBUG
            print("Surah loading error:", error)
            #endif
        }

        isLoading = false
    }
}
