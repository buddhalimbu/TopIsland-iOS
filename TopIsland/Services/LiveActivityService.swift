import Foundation
import ActivityKit

/// Starts and ends Top Island's Live Activities (Lock Screen card, and the
/// Dynamic Island on iPhones that have one).
final class LiveActivityService {
    static let shared = LiveActivityService()

    var isAllowed: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    func start(_ state: IslandActivityAttributes.ContentState) {
        guard isAllowed else { return }
        Task {
            // One activity per kind: end an older one first.
            for activity in Activity<IslandActivityAttributes>.activities where activity.content.state.kind == state.kind {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            let content = ActivityContent(state: state, staleDate: state.end.addingTimeInterval(60))
            _ = try? Activity.request(attributes: IslandActivityAttributes(name: "Top Island"),
                                      content: content, pushType: nil)
        }
    }

    func end(kind: String) {
        Task {
            for activity in Activity<IslandActivityAttributes>.activities where activity.content.state.kind == kind {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}
