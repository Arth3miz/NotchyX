import ActivityKit
import Foundation

struct NotchyXAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var mode: String
        var title: String
        var subtitle: String
        var progress: Double
        var isPlaying: Bool
        var timerLabel: String
    }
    var sessionName: String
}
