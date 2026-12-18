import ActivityKit
import WidgetKit
import SwiftUI

struct NotchyXLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: NotchyXAttributes.self) { context in
            HStack {
                Text(context.state.title).foregroundStyle(.white)
                Spacer()
                Text(context.state.timerLabel).foregroundStyle(.green)
            }
            .padding()
            .activityBackgroundTint(.black)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.title)
                }
            } compactLeading: {
                Image(systemName: "waveform")
            } compactTrailing: {
                Text(context.state.timerLabel)
            } minimal: {
                Image(systemName: "waveform")
            }
        }
    }
}
