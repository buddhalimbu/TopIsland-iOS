import SwiftUI

/// The island inside the app, at the top of the screen around the notch.
/// Black pill when resting, liquid glass box when a notification opens.
struct IslandView: View {
    @EnvironmentObject var settings: IslandSettings
    @EnvironmentObject var model: IslandModel
    let screenWidth: CGFloat
    /// Width of the notch the pill wraps around (iPhone 11 to 14 have about 162 pt).
    var notchWidth: CGFloat = 162

    private var isBox: Bool { model.mode == .notification || model.mode == .expanded }

    private var size: CGSize {
        let w = CGFloat(settings.pillWidth), h = CGFloat(settings.pillHeight)
        switch model.mode {
        case .idle: return CGSize(width: w, height: h)
        case .music, .timer: return CGSize(width: min(screenWidth - 40, w + 50), height: h)
        case .notification: return CGSize(width: screenWidth - 28, height: 124)
        case .expanded: return CGSize(width: screenWidth - 20, height: 318)
        }
    }

    private var corner: CGFloat {
        switch model.mode {
        case .notification: return 34
        case .expanded: return 40
        default: return size.height / 2
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            background
            content
                .frame(width: size.width, height: size.height, alignment: .top)
                .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        }
        .frame(width: size.width, height: size.height)
        .contentShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .onTapGesture { tap() }
        .onLongPressGesture(minimumDuration: 0.35) { model.expand() }
        .animation(settings.spring, value: model.mode)
        .animation(settings.spring, value: settings.pillWidth)
        .animation(settings.spring, value: settings.pillHeight)
    }

    private func tap() {
        switch model.mode {
        case .notification: model.expand()
        case .expanded: break
        case .music: model.flash("Hold the island to see the player")
        case .timer: model.flash("Timer is running")
        case .idle: model.showNotification()
        }
    }

    // MARK: background

    @ViewBuilder private var background: some View {
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        if isBox {
            Color.clear.islandGlass(cornerRadius: corner, clear: settings.boxGlassClear, dim: 0.16)
        } else {
            switch settings.pillStyle {
            case .black:
                shape.fill(Color.black)
                    .overlay(shape.strokeBorder(Color.white.opacity(0.08), lineWidth: 0.6))
            case .tinted:
                Color.clear.islandGlass(cornerRadius: corner, clear: false, dim: 0.55)
            case .clear:
                Color.clear.islandGlass(cornerRadius: corner, clear: true, dim: 0.08)
            }
        }
    }

    // MARK: content

    @ViewBuilder private var content: some View {
        switch model.mode {
        case .idle:
            pillRow {
                Circle().fill(Color(red: 0.47, green: 0.9, blue: 0.55)).frame(width: 7, height: 7)
            } trailing: { EmptyView() }
        case .music:
            pillRow {
                AlbumArt(size: settings.pillHeight - 12)
            } trailing: {
                SoundBars(playing: model.musicPlaying)
            }
        case .timer:
            pillRow {
                Image(systemName: "timer").font(.system(size: 15, weight: .semibold)).foregroundStyle(.orange)
            } trailing: {
                if let end = model.timerEnd {
                    Text(timerInterval: Date()...max(end, Date()), countsDown: true)
                        .font(.system(size: 14, weight: .semibold).monospacedDigit())
                        .foregroundStyle(.orange)
                        .frame(width: 44, alignment: .trailing)
                }
            }
        case .notification:
            NotificationCompact(message: model.message, notchWidth: notchWidth)
                .transition(.opacity)
        case .expanded:
            ExpandedBox(notchWidth: notchWidth)
                .transition(.opacity)
        }
    }

    private func pillRow<L: View, T: View>(@ViewBuilder leading: () -> L, @ViewBuilder trailing: () -> T) -> some View {
        HStack(spacing: 0) {
            leading().padding(.leading, 12)
            Spacer(minLength: notchWidth)
            trailing().padding(.trailing, 12)
        }
        .frame(height: size.height)
        .transition(.opacity)
    }
}

/// Header row that wraps around the notch: icon on the left, time on the right.
struct NotchHeader: View {
    let notchWidth: CGFloat
    var body: some View {
        HStack {
            ChatAppBadge(size: 28)
            Spacer(minLength: notchWidth)
            Text("now").font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.8))
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
    }
}

struct NotificationCompact: View {
    let message: IslandMessage
    let notchWidth: CGFloat
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            NotchHeader(notchWidth: notchWidth)
            VStack(alignment: .leading, spacing: 2) {
                Text(message.sender).font(.system(size: 16, weight: .semibold))
                Text(message.text).font(.system(size: 14.5)).lineLimit(1).foregroundStyle(.white.opacity(0.92))
                Text("Tap to open · hold to expand").font(.system(size: 12, weight: .medium)).foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
        }
        .foregroundStyle(.white)
    }
}

struct ExpandedBox: View {
    @EnvironmentObject var model: IslandModel
    let notchWidth: CGFloat
    @FocusState private var typing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            NotchHeader(notchWidth: notchWidth)
            HStack(spacing: 12) {
                Avatar(letter: String(model.message.sender.prefix(1)))
                VStack(alignment: .leading, spacing: 1) {
                    Text(model.message.sender).font(.system(size: 17, weight: .semibold))
                    Text("\(model.message.app) · \(model.message.group)").font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .padding(.horizontal, 18)
            Text(model.message.text)
                .font(.system(size: 15))
                .lineLimit(3)
                .padding(.horizontal, 18)
            HStack {
                TextField("Reply to \(model.message.sender)…", text: $model.replyText)
                    .focused($typing)
                    .font(.system(size: 15))
                    .submitLabel(.send)
                    .onSubmit(send)
                Button(action: send) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.orange))
                }
                .accessibilityLabel("Send reply")
            }
            .padding(.leading, 16).padding(.trailing, 6)
            .frame(height: 44)
            .islandGlass(cornerRadius: 22, clear: true, dim: 0.06)
            .padding(.horizontal, 14)
            HStack(spacing: 10) {
                GlassCapsuleButton(title: "Reply") { typing = true }
                GlassCapsuleButton(title: "Mark read") { model.collapse() }
                GlassCapsuleButton(title: "Mute 1h") { model.collapse(); model.flash("Muted for 1 hour (sample)") }
            }
            .padding(.horizontal, 14)
        }
        .foregroundStyle(.white)
    }

    private func send() {
        typing = false
        model.replyText = ""
        model.collapse()
        model.flash("Sample reply. Top Island can't send into other apps.")
    }
}
