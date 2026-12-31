import SwiftUI

enum PillStyle: String, CaseIterable, Identifiable {
    case black, tinted, clear
    var id: String { rawValue }
    var label: String {
        switch self {
        case .black: return "Black"
        case .tinted: return "Tinted"
        case .clear: return "Clear"
        }
    }
}

/// Everything the user can change in Settings. Saved between launches.
final class IslandSettings: ObservableObject {
    // Island (portrait), in points
    @Published var pillWidth: Double = UserDefaults.standard.object(forKey: "pillWidth") as? Double ?? 190 { didSet { UserDefaults.standard.set(pillWidth, forKey: "pillWidth") } }
    @Published var pillHeight: Double = UserDefaults.standard.object(forKey: "pillHeight") as? Double ?? 40 { didSet { UserDefaults.standard.set(pillHeight, forKey: "pillHeight") } }
    @Published var pillTop: Double = UserDefaults.standard.object(forKey: "pillTop") as? Double ?? 3 { didSet { UserDefaults.standard.set(pillTop, forKey: "pillTop") } }
    @Published var pillStyleRaw: String = UserDefaults.standard.string(forKey: "pillStyle") ?? PillStyle.black.rawValue { didSet { UserDefaults.standard.set(pillStyleRaw, forKey: "pillStyle") } }

    // Landscape popup box, in the same sample units as the Android app (640 x 291 screen)
    @Published var boxWidth: Double = UserDefaults.standard.object(forKey: "boxWidth") as? Double ?? 310 { didSet { UserDefaults.standard.set(boxWidth, forKey: "boxWidth") } }
    @Published var boxHeight: Double = UserDefaults.standard.object(forKey: "boxHeight") as? Double ?? 130 { didSet { UserDefaults.standard.set(boxHeight, forKey: "boxHeight") } }
    @Published var boxCorners: Double = UserDefaults.standard.object(forKey: "boxCorners") as? Double ?? 20 { didSet { UserDefaults.standard.set(boxCorners, forKey: "boxCorners") } }
    @Published var boxFromCamera: Double = UserDefaults.standard.object(forKey: "boxFromCamera") as? Double ?? 73 { didSet { UserDefaults.standard.set(boxFromCamera, forKey: "boxFromCamera") } }
    @Published var boxFromTop: Double = UserDefaults.standard.object(forKey: "boxFromTop") as? Double ?? 20 { didSet { UserDefaults.standard.set(boxFromTop, forKey: "boxFromTop") } }

    // Animation
    @Published var speed: Double = UserDefaults.standard.object(forKey: "speed") as? Double ?? 0.92 { didSet { UserDefaults.standard.set(speed, forKey: "speed") } }
    @Published var bounce: Double = UserDefaults.standard.object(forKey: "bounce") as? Double ?? 0.82 { didSet { UserDefaults.standard.set(bounce, forKey: "bounce") } }
    @Published var swing: Double = UserDefaults.standard.object(forKey: "swing") as? Double ?? 54 { didSet { UserDefaults.standard.set(swing, forKey: "swing") } }

    // Glass
    @Published var boxGlassClear: Bool = UserDefaults.standard.object(forKey: "boxGlassClear") as? Bool ?? true { didSet { UserDefaults.standard.set(boxGlassClear, forKey: "boxGlassClear") } }

    var pillStyle: PillStyle {
        get { PillStyle(rawValue: pillStyleRaw) ?? .black }
        set { pillStyleRaw = newValue.rawValue }
    }

    /// Spring for every island change, from Speed and Bounce.
    var spring: Animation {
        let response = 0.75 - 0.5 * speed          // faster = shorter response
        let damping = 1.0 - 0.6 * bounce            // more bounce = less damping
        return .spring(response: max(0.15, response), dampingFraction: max(0.35, damping))
    }

    /// Converts the Android sample units (640 x 291) to points on this screen.
    func landscapeScale(for size: CGSize) -> CGFloat {
        max(size.width, size.height) / 640
    }

    func resetAll() {
        pillWidth = 190; pillHeight = 40; pillTop = 3; pillStyleRaw = PillStyle.black.rawValue
        boxWidth = 310; boxHeight = 130; boxCorners = 20; boxFromCamera = 73; boxFromTop = 20
        speed = 0.92; bounce = 0.82; swing = 54; boxGlassClear = true
    }
}
