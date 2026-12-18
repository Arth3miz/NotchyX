import SwiftUI
import ActivityKit

struct ContentView: View {
    @Environment(NotchyXStore.self) private var store
    @State private var selectedTab = 0
    @State private var currentActivity: Activity<NotchyXAttributes>?

    private let titlesEN = ["Music", "Calendar", "Alerts", "Shelf", "Weather", "Focus"]
    private let titlesID = ["Musik", "Kalender", "Notifikasi", "Shelf", "Cuaca", "Fokus"]

    var body: some View {
        @Bindable var store = store

        ZStack {
            LinearGradient(
                colors: [Color(red: 0.08, green: 0.09, blue: 0.14), Color(red: 0.03, green: 0.03, blue: 0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                HStack {
                    Text("NotchyX").font(.title2.bold()).foregroundStyle(.white)
                    Spacer()
                    Picker("Lang", selection: $store.lang) {
                        ForEach(AppLang.allCases, id: \.self) { lang in
                            Text(lang.rawValue).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 96)
                }
                .padding(.horizontal)

                VStack(spacing: 14) {
                    HStack {
                        Text(store.isID ? titlesID[selectedTab] : titlesEN[selectedTab])
                            .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                        Spacer()
                        Text(Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
                            .font(.caption2.monospacedDigit()).foregroundStyle(.white.opacity(0.8))
                    }

                    TabView(selection: $selectedTab) {
                        MusicModuleView().tag(0)
                        CalendarModuleView().tag(1)
                        NotificationModuleView().tag(2)
                        ShelfModuleView().tag(3)
                        WeatherModuleView().tag(4)
                        FocusModuleView().tag(5)
                    }
                    .frame(height: 190)
                    .tabViewStyle(.page(indexDisplayMode: .always))
                }
                .padding(16)
                .background(Color(red: 0.03, green: 0.03, blue: 0.04))
                .clipShape(RoundedRectangle(cornerRadius: 28))
                .padding(.horizontal)

                Button {
                    toggleLiveActivity()
                } label: {
                    Label(
                        currentActivity == nil
                        ? (store.isID ? "Tampilkan di Dynamic Island" : "Show on Dynamic Island")
                        : (store.isID ? "Hentikan Dynamic Island" : "Stop Dynamic Island"),
                        systemImage: currentActivity == nil ? "platter.filled.top.and.arrow.up.iphone" : "xmark.circle"
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 12)
        }
    }

    private func toggleLiveActivity() {
        if let activity = currentActivity {
            Task {
                await activity.end(nil, dismissalPolicy: .immediate)
                currentActivity = nil
            }
            return
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = NotchyXAttributes(sessionName: "NotchyX")
        let state = NotchyXAttributes.ContentState(
            mode: selectedTab == 5 ? "focus" : "music",
            title: selectedTab == 5 ? (store.isID ? "Sesi Fokus" : "Focus Session") : store.trackTitle,
            subtitle: selectedTab == 5 ? store.formattedFocusTime : store.trackArtist,
            progress: store.trackProgress,
            isPlaying: store.isPlaying,
            timerLabel: store.formattedFocusTime
        )
        currentActivity = try? Activity.request(attributes: attributes, content: .init(state: state, staleDate: nil))
    }
}