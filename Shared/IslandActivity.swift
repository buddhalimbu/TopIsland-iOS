import Foundation
import ActivityKit

/// The Live Activity that Top Island shows on the Lock Screen (and in the
/// Dynamic Island on iPhones that have one). It only ever shows Top Island's
/// own content: a timer or the demo player.
struct IslandActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        /// "timer" or "music"
        var kind: String
        var title: String
        var subtitle: String
        /// When the timer or the song started.
        var start: Date
        /// When the timer or the song ends.
        var end: Date
        var paused: Bool
    }

    var name: String
}
