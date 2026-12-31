import SwiftUI

/// Original art for the sample app icon in notifications (an orange chat bubble).
struct ChatAppBadge: View {
    var size: CGFloat = 28
    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
            .fill(LinearGradient(colors: [Color(red: 1, green: 0.55, blue: 0.16), Color(red: 1, green: 0.77, blue: 0.16)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: "ellipsis.bubble.fill")
                    .font(.system(size: size * 0.52, weight: .semibold))
                    .foregroundStyle(.white)
            )
    }
}

/// Original album art: a mountain under a moon.
struct AlbumArt: View {
    var size: CGFloat = 26
    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
            .fill(LinearGradient(colors: [Color(red: 1, green: 0.47, blue: 0.31), Color(red: 0.59, green: 0.16, blue: 0.71)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: size, height: size)
            .overlay(alignment: .bottom) {
                MountainShape().fill(Color(red: 0.16, green: 0.08, blue: 0.27))
                    .frame(width: size * 0.7, height: size * 0.45)
                    .padding(.bottom, size * 0.18)
            }
            .overlay(alignment: .topTrailing) {
                Circle().fill(Color(red: 1, green: 0.9, blue: 0.63))
                    .frame(width: size * 0.18, height: size * 0.18)
                    .padding(size * 0.18)
            }
    }
}

struct MountainShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.midX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// Moving sound bars for the music live activity.
struct SoundBars: View {
    var playing: Bool
    var color: Color = Color(red: 1, green: 0.47, blue: 0.59)
    var height: CGFloat = 16
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !playing)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { i in
                    let phase = sin(t * (5 + Double(i)) + Double(i) * 1.3)
                    Capsule()
                        .fill(color)
                        .frame(width: 2.6, height: playing ? height * (0.35 + 0.65 * abs(phase)) : height * 0.3)
                }
            }
            .frame(height: height)
        }
    }
}

struct Avatar: View {
    let letter: String
    var size: CGFloat = 44
    var body: some View {
        Circle().fill(Color(red: 1, green: 0.67, blue: 0.31))
            .frame(width: size, height: size)
            .overlay(Text(letter).font(.system(size: size * 0.45, weight: .bold)).foregroundStyle(Color(red: 0.31, green: 0.12, blue: 0)))
    }
}
