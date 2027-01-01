import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settings: IslandSettings
    @EnvironmentObject var model: IslandModel
    @StateObject private var pip = PiPService.shared
    @State private var showSettings = false

    var body: some View {
        GeometryReader { geo in
            let landscape = geo.size.width > geo.size.height
            ZStack(alignment: .top) {
                if landscape {
                    LandscapeDemo(size: geo.size, insets: geo.safeAreaInsets)
                } else {
                    Wallpaper()
                    ScrollView {
                        HomePanel(showSettings: $showSettings)
                            .padding(.horizontal, 16)
                            .padding(.top, 64)
                            .padding(.bottom, 40)
                    }
                    .scrollIndicators(.hidden)

                    if model.mode == .expanded {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                            .onTapGesture { model.collapse() }
                            .transition(.opacity)
                    }

                    ZStack(alignment: .top) {
                        // iOS floats the island out of this view. It sits under the notch.
                        PiPSourceView()
                            .frame(width: 80, height: 22)
                        IslandView(screenWidth: geo.size.width)
                    }
                    .padding(.top, settings.pillTop)
                    .frame(maxWidth: .infinity)
                    .ignoresSafeArea(edges: .top)
                }

                if let note = model.note {
                    VStack {
                        Spacer()
                        Text(note)
                            .font(.system(size: 14, weight: .medium))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 18).padding(.vertical, 12)
                            .islandGlass(cornerRadius: 22, clear: false, dim: 0.3)
                            .padding(.bottom, 30).padding(.horizontal, 24)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .allowsHitTesting(false)
                }
            }
            .animation(settings.spring, value: model.mode)
            .animation(.easeInOut(duration: 0.25), value: model.note)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView().environmentObject(settings).environmentObject(model)
        }
        .onAppear { pip.setUp(model: model, settings: settings) }
    }
}

struct HomePanel: View {
    @EnvironmentObject var settings: IslandSettings
    @EnvironmentObject var model: IslandModel
    @ObservedObject private var pip = PiPService.shared
    @Binding var showSettings: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Top Island").font(.system(size: 34, weight: .bold))
                Text("Tap the island for a notification. Hold it to open the glass box.")
                    .font(.system(size: 15)).foregroundStyle(.white.opacity(0.8))
            }
            .padding(.top, 8)

            GlassCard {
                Text("Try the island").font(.system(size: 17, weight: .semibold))
                row("Show a notification", systemImage: "bell.badge.fill") { model.showNotification() }
                row(model.musicPlaying ? "Stop the music" : "Play sample music",
                    systemImage: model.musicPlaying ? "stop.fill" : "play.fill") { model.toggleMusic() }
                row(model.timerRunning ? "Stop the timer" : "Start a 5 minute timer", systemImage: "timer") {
                    if model.timerRunning { model.stopTimer() } else { model.startTimer(minutes: 5) }
                }
                row("Send a test alert in 5 seconds", systemImage: "app.badge") { model.scheduleTestAlert() }
            }

            GlassCard {
                HStack {
                    Text("Float over other apps").font(.system(size: 17, weight: .semibold))
                    Spacer()
                    Circle().fill(pip.isActive ? Color.green : Color.white.opacity(0.3)).frame(width: 9, height: 9)
                        .accessibilityHidden(true)
                    Text(pip.isActive ? "Floating" : "Off").font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                }
                Text("The island floats in a picture-in-picture window while you use other apps. It shows Top Island's own music, timer and sample messages.")
                    .font(.system(size: 14)).foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                Picker("Shape", selection: $pip.shape) {
                    ForEach(FloatShape.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                VStack(alignment: .leading, spacing: 6) {
                    tip("arrow.down.right.and.arrow.up.left", "Pinch the floating window to make it smaller.")
                    tip("hand.draw", "Drag it to the top. iOS keeps it in a corner, not at the camera.")
                    tip("arrow.up.left.and.arrow.down.right", "For a notification it grows. Tap it once, then tap the open button to see the glass popup.")
                    tip("eye.slash", "Swipe it off the side to hide it, and back to show it.")
                }
                row(pip.isActive ? "Stop floating" : "Float the island now",
                    systemImage: "pip.enter") { pip.isActive ? pip.stop() : pip.start() }
                Toggle("Float when I leave the app", isOn: $pip.autoFloat)
                    .font(.system(size: 15, weight: .medium))
                    .tint(.orange)
                if let message = pip.message {
                    Text(message).font(.system(size: 13)).foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            GlassCard {
                Text("Lock Screen").font(.system(size: 17, weight: .semibold))
                Text(LiveActivityService.shared.isAllowed
                     ? "The sample music and the timer also show as a Live Activity card on your Lock Screen."
                     : "Live Activities are off for Top Island. Turn them on in Settings > Top Island.")
                    .font(.system(size: 14)).foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }

            GlassCard {
                row("Settings", systemImage: "slider.horizontal.3") { showSettings = true }
                Text("Turn the phone sideways to try the landscape popup.")
                    .font(.system(size: 13)).foregroundStyle(.white.opacity(0.7))
            }

            Text("On iPhone, apps can't read other apps' notifications or draw on top of other apps. Messages here are samples.")
                .font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(.white)
    }

    private func tip(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon).frame(width: 20).opacity(0.8)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .font(.system(size: 13.5))
        .foregroundStyle(.white.opacity(0.85))
    }

    private func row(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage).frame(width: 22)
                Text(title)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).opacity(0.5)
            }
            .font(.system(size: 16, weight: .medium))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// The island and its popup box in landscape, over a sample game.
struct LandscapeDemo: View {
    @EnvironmentObject var settings: IslandSettings
    @EnvironmentObject var model: IslandModel
    let size: CGSize
    let insets: EdgeInsets
    @State private var swung = false

    private var notchOnLeft: Bool { insets.leading >= insets.trailing }

    var body: some View {
        let k = settings.landscapeScale(for: size)
        let pillLength = CGFloat(settings.pillWidth)
        let pillThickness = CGFloat(settings.pillHeight)
        let boxW = CGFloat(settings.boxWidth) * k, boxH = CGFloat(settings.boxHeight) * k
        let boxX = 32 + CGFloat(settings.boxFromCamera) * k
        let boxY = CGFloat(settings.boxFromTop) * k
        let showBox = model.mode == .notification || model.mode == .expanded

        ZStack(alignment: .topLeading) {
            GameScene()

            Capsule().fill(Color.black)
                .frame(width: pillThickness, height: pillLength)
                .position(x: notchOnLeft ? pillThickness / 2 + 3 : size.width - pillThickness / 2 - 3, y: size.height / 2)
                .onTapGesture { model.showNotification(autoClose: false) }
                .ignoresSafeArea()

            if showBox {
                box(width: boxW, height: boxH, corner: CGFloat(settings.boxCorners) * k)
                    .rotation3DEffect(.degrees(swung ? 0 : settings.swing), axis: (x: 0, y: 1, z: 0),
                                      anchor: notchOnLeft ? .leading : .trailing, perspective: 0.6)
                    .scaleEffect(swung ? 1 : 0.6, anchor: notchOnLeft ? .leading : .trailing)
                    .opacity(swung ? 1 : 0)
                    .offset(x: notchOnLeft ? boxX : size.width - boxX - boxW, y: boxY)
                    .ignoresSafeArea()
                    .onAppear { withAnimation(settings.spring) { swung = true } }
                    .onDisappear { swung = false }
            }
        }
        .frame(width: size.width, height: size.height)
    }

    private func box(width: CGFloat, height: CGFloat, corner: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                ChatAppBadge(size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(model.message.sender).font(.system(size: 16, weight: .semibold))
                    Text(model.message.text).font(.system(size: 13.5)).lineLimit(2).foregroundStyle(.white.opacity(0.9))
                }
                Spacer(minLength: 0)
                Text("now").font(.system(size: 12.5, weight: .medium)).foregroundStyle(.white.opacity(0.75))
            }
            Spacer(minLength: 0)
            HStack(spacing: 10) {
                GlassCapsuleButton(title: "Reply") { model.collapse(); model.flash("Sample reply") }
                GlassCapsuleButton(title: "Mark read") { model.collapse() }
                GlassCapsuleButton(title: "Hide") { model.collapse() }
            }
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(width: width, height: height)
        .islandGlass(cornerRadius: corner, clear: settings.boxGlassClear, dim: 0.16)
    }
}
