import WidgetKit
import SwiftUI
import ActivityKit

@main
struct TopIslandWidgetsBundle: WidgetBundle {
    var body: some Widget {
        IslandLiveActivity()
    }
}

struct IslandLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandActivityAttributes.self) { context in
            LockScreenCard(state: context.state)
                .activityBackgroundTint(Color.black.opacity(0.35))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            // Only used on iPhones that have a Dynamic Island.
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: context.state.kind == "timer" ? "timer" : "music.note")
                        .font(.title2).foregroundStyle(.orange)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: context.state.start...context.state.end, countsDown: true)
                        .monospacedDigit().frame(width: 56)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading) {
                        Text(context.state.title).font(.headline)
                        Text(context.state.subtitle).font(.subheadline).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } compactLeading: {
                Image(systemName: context.state.kind == "timer" ? "timer" : "music.note").foregroundStyle(.orange)
            } compactTrailing: {
                Text(timerInterval: context.state.start...context.state.end, countsDown: true)
                    .monospacedDigit().frame(width: 44).foregroundStyle(.orange)
            } minimal: {
                Image(systemName: context.state.kind == "timer" ? "timer" : "music.note").foregroundStyle(.orange)
            }
        }
    }
}

/// The glass style card on the Lock Screen (sample 6).
struct LockScreenCard: View {
    let state: IslandActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                art
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title).font(.system(size: 16, weight: .semibold))
                    Text(state.subtitle).font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
                if state.kind == "timer" {
                    Text(timerInterval: state.start...state.end, countsDown: true)
                        .font(.system(size: 28, weight: .semibold).monospacedDigit())
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 96)
                } else {
                    Image(systemName: "waveform").foregroundStyle(Color(red: 1, green: 0.55, blue: 0.63))
                }
            }
            ProgressView(timerInterval: state.start...state.end, countsDown: state.kind == "timer") {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
            .tint(.white)
        }
        .foregroundStyle(.white)
        .padding(16)
    }

    @ViewBuilder private var art: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(LinearGradient(colors: state.kind == "timer"
                                 ? [Color.orange, Color(red: 0.9, green: 0.35, blue: 0.2)]
                                 : [Color(red: 1, green: 0.47, blue: 0.31), Color(red: 0.59, green: 0.16, blue: 0.71)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: 52, height: 52)
            .overlay(Image(systemName: state.kind == "timer" ? "timer" : "music.note")
                .font(.system(size: 22, weight: .semibold)).foregroundStyle(.white))
    }
}
