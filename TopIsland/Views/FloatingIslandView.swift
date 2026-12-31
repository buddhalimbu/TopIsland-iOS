import SwiftUI

/// What the floating picture-in-picture window shows over other apps.
/// It is drawn by Top Island, so it can only show Top Island's own content.
struct FloatingIslandView: View {
    @EnvironmentObject var model: IslandModel

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            ZStack {
                Color.black
                HStack(spacing: h * 0.14) {
                    leading(h)
                    VStack(alignment: .leading, spacing: h * 0.02) {
                        title.font(.system(size: h * 0.2, weight: .semibold))
                        subtitle.font(.system(size: h * 0.15, weight: .medium)).foregroundStyle(.white.opacity(0.65))
                    }
                    .lineLimit(1)
                    Spacer(minLength: 0)
                    trailing(h)
                }
                .padding(.horizontal, h * 0.22)
                .foregroundStyle(.white)
            }
        }
        .ignoresSafeArea()
    }

    @ViewBuilder private func leading(_ h: CGFloat) -> some View {
        switch model.mode {
        case .music: AlbumArt(size: h * 0.56)
        case .timer: Image(systemName: "timer").font(.system(size: h * 0.3, weight: .semibold)).foregroundStyle(.orange)
        case .notification, .expanded: ChatAppBadge(size: h * 0.5)
        case .idle: Circle().fill(Color(red: 0.47, green: 0.9, blue: 0.55)).frame(width: h * 0.12, height: h * 0.12)
        }
    }

    @ViewBuilder private var title: some View {
        switch model.mode {
        case .music: Text(model.trackTitle)
        case .timer: Text("Timer")
        case .notification, .expanded: Text(model.message.sender)
        case .idle: Text("Top Island")
        }
    }

    @ViewBuilder private var subtitle: some View {
        switch model.mode {
        case .music: Text(model.trackArtist)
        case .timer: Text("Counting down")
        case .notification, .expanded: Text(model.message.text)
        case .idle: TimelineView(.periodic(from: .now, by: 1)) { ctx in
            Text(ctx.date, style: .time)
        }
        }
    }

    @ViewBuilder private func trailing(_ h: CGFloat) -> some View {
        switch model.mode {
        case .music: SoundBars(playing: model.musicPlaying, height: h * 0.34)
        case .timer:
            if let end = model.timerEnd {
                Text(timerInterval: Date()...max(end, Date()), countsDown: true)
                    .font(.system(size: h * 0.24, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.orange)
            }
        default: EmptyView()
        }
    }
}
