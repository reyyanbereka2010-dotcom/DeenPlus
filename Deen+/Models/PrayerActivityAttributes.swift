//
//  PrayerActivityAttributes.swift
//  Deen+
//
//  Created by Reyyan Bereka on 9/18/26.
//

/**
 * [INPUT]: depends on ActivityAttributes from ActivityKit and Date from Foundation
 * [OUTPUT]: exports nonisolated PrayerActivityAttributes and its nested ContentState
 * [POS]: shared Live Activity model compiled into both Deen+ and DeenWidget targets
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import ActivityKit
import Foundation

#if compiler(>=6.2)
nonisolated public struct PrayerActivityAttributes: ActivityAttributes, Sendable {
    nonisolated public struct ContentState: Codable, Hashable, Sendable {
        public var nextPrayerName: String
        public var nextPrayerDate: Date
        public var formattedTime: String
        public var iconName: String

        public init(nextPrayerName: String, nextPrayerDate: Date, formattedTime: String, iconName: String) {
            self.nextPrayerName = nextPrayerName
            self.nextPrayerDate = nextPrayerDate
            self.formattedTime = formattedTime
            self.iconName = iconName
        }
    }

    public var locationName: String

    public init(locationName: String) {
        self.locationName = locationName
    }
}
#else
public struct PrayerActivityAttributes: ActivityAttributes, Sendable {
    public struct ContentState: Codable, Hashable, Sendable {
        public var nextPrayerName: String
        public var nextPrayerDate: Date
        public var formattedTime: String
        public var iconName: String

        public init(nextPrayerName: String, nextPrayerDate: Date, formattedTime: String, iconName: String) {
            self.nextPrayerName = nextPrayerName
            self.nextPrayerDate = nextPrayerDate
            self.formattedTime = formattedTime
            self.iconName = iconName
        }
    }

    public var locationName: String

    public init(locationName: String) {
        self.locationName = locationName
    }
}
#endif
