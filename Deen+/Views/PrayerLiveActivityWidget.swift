/**
 * [INPUT]: depends on ActivityKit, SwiftUI, WidgetKit, PrayerActivityAttributes, DeenColor, DeenType
 * [OUTPUT]: exports PrayerLiveActivityWidgetView and PrayerLiveActivityWidget
 * [POS]: Lock Screen and Dynamic Island Live Activity UI shared between Deen+ and DeenWidget
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import ActivityKit
import SwiftUI
import WidgetKit

public struct PrayerLiveActivityWidgetView: View {
    public let context: ActivityViewContext<PrayerActivityAttributes>

    public init(context: ActivityViewContext<PrayerActivityAttributes>) {
        self.context = context
    }

    public var body: some View {
        HStack(spacing: 14) {
            Image(systemName: context.state.iconName)
                .font(DeenType.heading(.bold))
                .foregroundStyle(DeenColor.terracotta)
                .frame(width: 40, height: 40)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(context.state.nextPrayerName)
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                Text("\(context.state.formattedTime) · \(context.attributes.locationName)")
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .lineLimit(1)
            }

            Spacer()

            Text(context.state.nextPrayerDate, style: .timer)
                .font(DeenType.heading(.bold))
                .foregroundStyle(DeenColor.terracotta)
                .multilineTextAlignment(.trailing)
        }
        .padding(16)
        .activityBackgroundTint(DeenColor.canvas)
        .activitySystemActionForegroundColor(DeenColor.terracotta)
    }
}

public struct PrayerLiveActivityWidget: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: PrayerActivityAttributes.self) { context in
            PrayerLiveActivityWidgetView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        Image(systemName: context.state.iconName)
                            .font(DeenType.body(.bold))
                            .foregroundStyle(DeenColor.terracotta)

                        Text(context.state.nextPrayerName)
                            .font(DeenType.body(.bold))
                            .foregroundStyle(DeenColor.ink)
                    }
                    .padding(.leading, 4)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.nextPrayerDate, style: .timer)
                        .font(DeenType.body(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                        .multilineTextAlignment(.trailing)
                        .padding(.trailing, 4)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(context.attributes.locationName)
                            .font(DeenType.label(.regular))
                            .foregroundStyle(DeenColor.ink)
                        Spacer()
                        Text(context.state.formattedTime)
                            .font(DeenType.label(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                    }
                    .padding(.horizontal, 4)
                }
            } compactLeading: {
                HStack(spacing: 4) {
                    Image(systemName: context.state.iconName)
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                    Text(context.state.nextPrayerName)
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.ink)
                }
            } compactTrailing: {
                Text(context.state.nextPrayerDate, style: .timer)
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            } minimal: {
                Image(systemName: context.state.iconName)
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            }
            .keylineTint(DeenColor.terracotta)
        }
    }
}
