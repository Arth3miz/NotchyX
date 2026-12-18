import SwiftUI
import ActivityKit

struct ContentView: View {
    @Environment(NotchyXStore.self) private var store
    @State private var selectedTab = 0
    @State private var currentActivity: Activity<NotchyXAttributes>?
    @Environment(\\.scenePhase) private var scenePhase
    
    // State untuk Simulasi iPhone 17 Dynamic Island
    @State private var islandExpanded = false
    @State private var islandMode: IslandMode = .music
    
    enum IslandMode {
        case music, focus, notification, weather
    }

    private let titlesEN = ["Music", "Calendar", "Alerts", "Shelf", "Weather", "Focus"]
    private let titlesID = ["Musik", "Kalender", "Notifikasi", "Shelf", "Cuaca", "Fokus"]

    var body: some View {
        @Bindable var store = store

        ZStack {
            // Background Gradasi iOS 17 Dark
            LinearGradient(
                colors: [Color(red: 0.08, green: 0.09, blue: 0.14), Color(red: 0.03, green: 0.03, blue: 0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                // 1. SIMULASI IPHONE 17 DYNAMIC ISLAND (Untuk iPhone SE 2)
                VStack(spacing: 0) {
                    if !islandExpanded {
                        // PIL COLLAPSED
                        HStack(spacing: 8) {
                            HStack(spacing: 4) {
                                Image(systemName: store.isPlaying ? "waveform" : "pause.fill")
                                    .foregroundStyle(.green)
                                    .font(.caption2)
                                if store.isPlaying {
                                    Text("Playing")
                                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                            }
                            Spacer()
                            // Center camera pill indicator
                            Capsule()
                                .fill(Color.black.opacity(0.4))
                                .frame(width: 12, height: 6)
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "timer")
                                    .font(.caption2)
                                    .foregroundStyle(.orange)
                                Text(store.formattedFocusTime)
                                    .font(.system(size: 10, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                        .padding(.horizontal, 14)
                        .frame(width: 240, height: 32)
                        .background(Color.black)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 0.8))
                        .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 3)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.72, blendDuration: 0)) {
                                islandExpanded = true
                            }
                        }
                    } else {
                        // PIL EXPANDED (iOS 17 Style Expanded Island)
                        VStack(spacing: 10) {
                            HStack {
                                HStack(spacing: 6) {
                                    Image(systemName: "circle.fill")
                                        .foregroundStyle(.green)
                                        .font(.system(size: 6))
                                    Text("NOTCHYX DYNAMIC ISLAND (iPhone 17 Mode)")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                                Spacer()
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72, blendDuration: 0)) {
                                        islandExpanded = false
                                    }
                                } label: {
                                    Image(systemName: "chevron.up.circle.fill")
                                        .foregroundStyle(.white.opacity(0.6))
                                        .font(.subheadline)
                                }
                            }
                            
                            // Konten Dynamic Island Berdasarkan Mode
                            HStack(spacing: 12) {
                                AsyncImage(url: store.artworkURL) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.green.opacity(0.2))
                                        .overlay(Image(systemName: "music.note").foregroundStyle(.green))
                                }
                                .frame(width: 44, height: 44)
                                .clipShape(RoundedRectangle(cornerRadius: 10))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(store.trackTitle)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text(store.trackArtist)
                                        .font(.system(size: 11))
                                        .foregroundStyle(.white.opacity(0.6))
                                        .lineLimit(1)
                                }
                                Spacer()
                                HStack(spacing: 14) {
                                    Button { store.togglePlayPause() } label: {
                                        Image(systemName: store.isPlaying ? "pause.fill" : "play.fill")
                                            .font(.title3)
                                            .foregroundStyle(.white)
                                    }
                                    Button { store.skipTrack(forward: true) } label: {
                                        Image(systemName: "forward.fill")
                                            .font(.body)
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            .padding(.top, 4)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.15), lineWidth: 1))
                        .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
                        .padding(.horizontal, 14)
                    }
                }
                .padding(.top, 6)
                .zIndex(10)

                // 2. HEADER APLIKASI
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("NotchyX")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                        Text("iPhone SE 2 • iOS 17 Mode")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.blue)
                    }
                    Spacer()
                    Picker("Lang", selection: $store.lang) {
                        ForEach(AppLang.allCases, id: \.self) { lang in
                            Text(lang.rawValue).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 84)
                }
                .padding(.horizontal, 16)

                // 3. TAB VIEW UTAMA (MODULAR CARD)
                VStack(spacing: 10) {
                    HStack {
                        Text(store.isID ? titlesID[selectedTab] : titlesEN[selectedTab])
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                        Spacer()
                        HStack(spacing: 6) {
                            Circle()
                                .fill(store.focusRunning || store.isPlaying ? Color.green : Color.gray)
                                .frame(width: 6, height: 6)
                            Text(Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
                                .font(.system(size: 10, weight: .medium).monospacedDigit())
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }

                    TabView(selection: $selectedTab) {
                        MusicModuleView().tag(0)
                        CalendarModuleView().tag(1)
                        NotificationModuleView().tag(2)
                        ShelfModuleView().tag(3)
                        WeatherModuleView().tag(4)
                        FocusModuleView().tag(5)
                    }
                    .frame(height: 165)
                    .tabViewStyle(.page(indexDisplayMode: .always))
                }
                .padding(14)
                .background(Color(red: 0.04, green: 0.04, blue: 0.06))
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.08), lineWidth: 1))
                .padding(.horizontal, 14)

                // 4. TOMBOL LIVE ACTIVITY / DYNAMIC ISLAND
                Button {
                    toggleLiveActivity()
                } label: {
                    Label(
                        currentActivity == nil
                        ? (store.isID ? "Aktifkan Dynamic Island" : "Enable Dynamic Island")
                        : (store.isID ? "Matikan Dynamic Island" : "Disable Dynamic Island"),
                        systemImage: currentActivity == nil ? "iphone.radiowaves.left.and.right" : "xmark.circle"
                    )
                    .font(.system(size: 12, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                }
                .buttonStyle(.borderedProminent)
                .tint(currentActivity == nil ? .blue : .red.opacity(0.85))
                .padding(.horizontal, 14)

                Spacer(minLength: 4)
            }
            .padding(.vertical, 8)
            .onChange(of: scenePhase) { _, phase in
                if phase == .background || phase == .inactive {
                    updateLiveActivity()
                }
            }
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

    private func updateLiveActivity() {
        guard let activity = currentActivity else { return }
        let state = NotchyXAttributes.ContentState(
            mode: selectedTab == 5 ? "focus" : "music",
            title: selectedTab == 5 ? (store.isID ? "Sesi Fokus" : "Focus Session") : store.trackTitle,
            subtitle: selectedTab == 5 ? store.formattedFocusTime : store.trackArtist,
            progress: store.trackProgress,
            isPlaying: store.isPlaying,
            timerLabel: store.formattedFocusTime
        )
        Task {
            await activity.update(.init(state: state, staleDate: nil))
        }
    }
}