import AVKit
import AVFoundation
import SwiftUI
import Combine

/// How thin the floating window is. iOS sets its size on screen from this
/// shape; you can pinch the window to make it smaller or bigger.
enum FloatShape: String, CaseIterable, Identifiable {
    case extraThin, thin, slim
    var id: String { rawValue }
    var label: String {
        switch self {
        case .extraThin: return "Extra thin"
        case .thin: return "Thin"
        case .slim: return "Slim"
        }
    }
    /// Width to height, used while the island is resting, playing music or timing.
    var restingSize: CGSize {
        switch self {
        case .extraThin: return CGSize(width: 1200, height: 140)
        case .thin: return CGSize(width: 1200, height: 190)
        case .slim: return CGSize(width: 1200, height: 260)
        }
    }
    /// The window grows to this shape for a notification.
    static let notificationSize = CGSize(width: 1200, height: 400)
}

/// The "floating trick": a picture-in-picture window that shows Top Island's
/// own island over other apps. iOS draws and places the window; touches inside
/// it are not passed to the app.
final class PiPService: NSObject, ObservableObject, AVPictureInPictureControllerDelegate {
    static let shared = PiPService()

    @Published var isActive = false
    @Published var isPossible = false
    @Published var message: String?
    @Published var shape: FloatShape = FloatShape(rawValue: UserDefaults.standard.string(forKey: "floatShape") ?? "") ?? .thin {
        didSet {
            UserDefaults.standard.set(shape.rawValue, forKey: "floatShape")
            applySize()
        }
    }
    @Published var autoFloat: Bool = UserDefaults.standard.object(forKey: "autoFloat") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(autoFloat, forKey: "autoFloat")
            controller?.canStartPictureInPictureAutomaticallyFromInline = autoFloat
            if autoFloat { keepAlive() }
        }
    }

    /// Placed inside the app where the island sits; iOS animates the floating
    /// window out of it and back into it.
    let sourceView: UIView = {
        let v = UIView()
        v.backgroundColor = .black
        v.isUserInteractionEnabled = false
        return v
    }()

    private var controller: AVPictureInPictureController?
    private var callController: AVPictureInPictureVideoCallViewController?
    private var host: UIHostingController<AnyView>?
    private var possibleObservation: NSKeyValueObservation?
    private var silentPlayer: AVAudioPlayer?
    private var modeWatch: AnyCancellable?
    private weak var model: IslandModel?

    var isSupported: Bool { AVPictureInPictureController.isPictureInPictureSupported() }

    func setUp(model: IslandModel, settings: IslandSettings) {
        guard controller == nil else { return }
        guard isSupported else {
            message = "This iPhone doesn't support picture in picture."
            return
        }
        configureAudio()

        let call = AVPictureInPictureVideoCallViewController()
        call.preferredContentSize = shape.restingSize
        call.view.backgroundColor = .black

        let root = AnyView(FloatingIslandView().environmentObject(model).environmentObject(settings))
        let host = UIHostingController(rootView: root)
        host.view.backgroundColor = .black
        host.view.translatesAutoresizingMaskIntoConstraints = false
        call.addChild(host)
        call.view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: call.view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: call.view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: call.view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: call.view.bottomAnchor),
        ])
        host.didMove(toParent: call)

        let source = AVPictureInPictureController.ContentSource(activeVideoCallSourceView: sourceView,
                                                                 contentViewController: call)
        let pip = AVPictureInPictureController(contentSource: source)
        pip.delegate = self
        pip.canStartPictureInPictureAutomaticallyFromInline = autoFloat
        possibleObservation = pip.observe(\.isPictureInPicturePossible, options: [.initial, .new]) { [weak self] c, _ in
            DispatchQueue.main.async { self?.isPossible = c.isPictureInPicturePossible }
        }

        self.callController = call
        self.host = host
        self.controller = pip
        self.model = model
        // The floating window grows for a notification and shrinks back after.
        modeWatch = model.$mode.removeDuplicates().sink { [weak self] _ in
            DispatchQueue.main.async { self?.applySize() }
        }
        if autoFloat { keepAlive() }
    }

    func start() {
        keepAlive()
        guard let controller else { message = "The floating island isn't ready. Reopen the app."; return }
        if controller.isPictureInPicturePossible {
            controller.startPictureInPicture()
        } else {
            message = "iOS isn't ready to float the island yet. Wait a second and try again."
        }
    }

    func stop() {
        controller?.stopPictureInPicture()
    }

    private func applySize() {
        guard let call = callController else { return }
        let mode = model?.mode ?? .idle
        let size = (mode == .notification || mode == .expanded) ? FloatShape.notificationSize : shape.restingSize
        if call.preferredContentSize != size { call.preferredContentSize = size }
    }

    // MARK: audio keeps the app running so the floating island can update

    private func configureAudio() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func keepAlive() {
        configureAudio()
        if silentPlayer == nil {
            silentPlayer = try? AVAudioPlayer(data: PiPService.silentWAV())
            silentPlayer?.numberOfLoops = -1
            silentPlayer?.volume = 0.01
        }
        if silentPlayer?.isPlaying == false { silentPlayer?.play() }
    }

    private func letGo() {
        guard !autoFloat else { return }
        silentPlayer?.stop()
    }

    /// One second of silence, 8 kHz, 16-bit mono.
    private static func silentWAV() -> Data {
        let sampleRate: UInt32 = 8000
        let samples = Int(sampleRate)
        let dataSize = UInt32(samples * 2)
        var d = Data()
        func u32(_ v: UInt32) { var x = v.littleEndian; d.append(Data(bytes: &x, count: 4)) }
        func u16(_ v: UInt16) { var x = v.littleEndian; d.append(Data(bytes: &x, count: 2)) }
        d.append("RIFF".data(using: .ascii)!); u32(36 + dataSize)
        d.append("WAVE".data(using: .ascii)!)
        d.append("fmt ".data(using: .ascii)!); u32(16); u16(1); u16(1); u32(sampleRate); u32(sampleRate * 2); u16(2); u16(16)
        d.append("data".data(using: .ascii)!); u32(dataSize)
        d.append(Data(count: Int(dataSize)))
        return d
    }

    // MARK: AVPictureInPictureControllerDelegate

    func pictureInPictureControllerDidStartPictureInPicture(_ c: AVPictureInPictureController) {
        DispatchQueue.main.async { self.isActive = true; self.message = nil }
    }

    func pictureInPictureControllerDidStopPictureInPicture(_ c: AVPictureInPictureController) {
        DispatchQueue.main.async { self.isActive = false; self.letGo() }
    }

    func pictureInPictureController(_ c: AVPictureInPictureController,
                                    failedToStartPictureInPictureWithError error: Error) {
        DispatchQueue.main.async {
            self.isActive = false
            self.message = "iOS didn't start the floating island: \(error.localizedDescription)"
        }
    }

    func pictureInPictureController(_ c: AVPictureInPictureController,
                                    restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        // Opening the app from the floating window: show the glass popup for a notification.
        DispatchQueue.main.async { self.model?.openedFromFloat() }
        completionHandler(true)
    }
}

/// Puts the picture-in-picture source view into the SwiftUI layout.
struct PiPSourceView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView { PiPService.shared.sourceView }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
