import SwiftUI
import UserNotifications

enum IslandMode: Equatable {
    case idle, music, timer, notification, expanded
}

struct IslandMessage: Equatable {
    var sender: String
    var app: String
    var group: String
    var text: String
}

/// What the island is showing right now. One shared instance drives the
/// in-app island, the floating picture-in-picture island and the Live Activity.
final class IslandModel: ObservableObject {
    static weak var shared: IslandModel?

    @Published var mode: IslandMode = .idle
    @Published var message = IslandMessage(
        sender: "Aarav", app: "Guffly", group: "Friends group",
        text: "Are you coming to the momo place tonight? We booked the table for 8 PM. Bring Maya too if she is free.")
    @Published var replyText = ""
    @Published var note: String?

    // Demo player (Top Island's own sample track, no real audio file)
    @Published var musicPlaying = false
    @Published var musicStart = Date()
    let musicLength: TimeInterval = 214
    let trackTitle = "Saanjh ko Hawa"
    let trackArtist = "Lo-fi Kathmandu"

    // Timer
    @Published var timerEnd: Date?

    private var collapseWork: DispatchWorkItem?

    init() { IslandModel.shared = self }

    var musicEnd: Date { musicStart.addingTimeInterval(musicLength) }
    var timerRunning: Bool { (timerEnd ?? .distantPast) > Date() }

    /// The mode the island falls back to when a notification closes.
    var restingMode: IslandMode {
        if timerRunning { return .timer }
        if musicPlaying { return .music }
        return .idle
    }

    // MARK: notifications

    func showNotification(autoClose: Bool = true) {
        collapseWork?.cancel()
        mode = .notification
        guard autoClose else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.mode == .notification else { return }
            self.mode = self.restingMode
        }
        collapseWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: work)
    }

    /// Called when you open Top Island from the floating window.
    func openedFromFloat() {
        if mode == .notification || mode == .expanded { expand() }
    }

    func expand() {
        collapseWork?.cancel()
        mode = .expanded
    }

    func collapse() {
        collapseWork?.cancel()
        mode = restingMode
    }

    func flash(_ text: String) {
        note = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { [weak self] in
            if self?.note == text { self?.note = nil }
        }
    }

    /// Sends a real notification from Top Island in a few seconds, so you can
    /// leave the app and see iOS show it as a banner.
    func scheduleTestAlert(after seconds: TimeInterval = 5) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                guard granted else { self.flash("Notifications are off for Top Island in Settings"); return }
                let content = UNMutableNotificationContent()
                content.title = self.message.sender
                content.subtitle = self.message.app
                content.body = self.message.text
                content.sound = .default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
                center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger))
                self.flash("Test alert in \(Int(seconds)) seconds. Leave the app to see it.")
                // The island (and the floating window) shows it too, and stays open until you tap it.
                DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { self.showNotification(autoClose: false) }
            }
        }
    }

    // MARK: music

    func toggleMusic() {
        if musicPlaying { stopMusic() } else { startMusic() }
    }

    func startMusic() {
        musicStart = Date()
        musicPlaying = true
        if mode == .idle { mode = .music }
        LiveActivityService.shared.start(.init(kind: "music", title: trackTitle, subtitle: trackArtist,
                                               start: musicStart, end: musicEnd, paused: false))
    }

    func stopMusic() {
        musicPlaying = false
        if mode == .music { mode = restingMode }
        LiveActivityService.shared.end(kind: "music")
    }

    // MARK: timer

    func startTimer(minutes: Double) {
        let start = Date()
        timerEnd = start.addingTimeInterval(minutes * 60)
        if mode == .idle || mode == .music { mode = .timer }
        LiveActivityService.shared.start(.init(kind: "timer", title: "Timer", subtitle: "\(Int(minutes)) min",
                                               start: start, end: timerEnd!, paused: false))
        DispatchQueue.main.asyncAfter(deadline: .now() + minutes * 60 + 0.5) { [weak self] in
            guard let self, !self.timerRunning else { return }
            if self.mode == .timer { self.mode = self.restingMode }
        }
    }

    func stopTimer() {
        timerEnd = nil
        if mode == .timer { mode = restingMode }
        LiveActivityService.shared.end(kind: "timer")
    }
}
