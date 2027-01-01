import SwiftUI

/// What the floating picture-in-picture window shows over other apps.
/// It is drawn by Top Island, so it can only show Top Island's own content.
/// iOS gives the window its own rounded corners; inside it we draw a pill.
struct FloatingIslandView: View {
    @EnvironmentObject var model: IslandModel

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let thin = w / max(h, 1) > 3.5
            ZStack {
                Color.black
                if thin { pillRow(h: h) } else { notificationCard(h: h) }
            }
            .foregroundStyle(.white)
        }
        .ignoresSafeArea()
    }

    // Resting, music and timer: one centred line, like the pill in the app.
    private func pillRow(h: CGFloat) -> some View {
        HStack(spacing: h * 0.22) {
            leading(h)
            title
                .font(.system(size: h * 0.36, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            trailing(h)
        }
        .padding(.horizontal, h * 0.45)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // A notification: the window grows and shows who it's from and the message.
    private func notificationCard(h: CGFloat) -> some View {
        HStack(alignment: .center, spacing: h * 0.08) {
            ChatAppBadge(size: h * 0.34)
            VStack(alignment: .leading, spacing: h * 0.02) {
                Text(model.message.sender).font(.system(size: h * 0.15, weight: .semibold))
                Text(model.message.text).font(.system(size: h * 0.12)).foregroundStyle(.white.opacity(0.85))
                    .lineLimit(2)
                Text("Open Top Island to reply").font(.system(size: h * 0.09, weight: .medium))
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, h * 0.12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder private func leading(_ h: CGFloat) -> some View {
        switch model.mode {
        case .music: AlbumArt(size: h * 0.6)
        case .timer: Image(systemName: "timer").font(.system(size: h * 0.38, weight: .semibold)).foregroundStyle(.orange)
        case .notification, .expanded: ChatAppBadge(size: h * 0.55)
        case .idle: Circle().fill(Color(red: 0.47, green: 0.9, blue: 0.55)).frame(width: h * 0.16, height: h * 0.16)
        }
    }

    @ViewBuilder private var title: some View {
        switch model.mode {
        case .music: Text(model.trackTitle)
        case .timer: Text("Timer")
        case .notification, .expanded: Text(model.message.sender)
        case .idle: TimelineView(.periodic(from: .now, by: 1)) { ctx in
            Text(ctx.date, style: .time)
        }
        }
    }

    @ViewBuilder private func trailing(_ h: CGFloat) -> some View {
        switch model.mode {
        case .music: SoundBars(playing: model.musicPlaying, height: h * 0.4)
        case .timer:
            if let end = model.timerEnd {
                Text(timerInterval: Date()...max(end, Date()), countsDown: true)
                    .font(.system(size: h * 0.34, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.orange)
                    .fixedSize()
            }
        default: EmptyView()
        }
    }
}
