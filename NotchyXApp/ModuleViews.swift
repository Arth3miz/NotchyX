import SwiftUI

struct MusicModuleView: View {
    @Environment(NotchyXStore.self) private var store

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                AsyncImage(url: store.artworkURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(LinearGradient(colors: [.green.opacity(0.8), .black], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(Image(systemName: "waveform").foregroundStyle(.white))
                }
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 2) {
                    Text(store.trackTitle).font(.headline).foregroundStyle(.white)
                    Text(store.trackArtist).font(.caption).foregroundStyle(.white.opacity(0.65))
                }
                Spacer()
                if !store.spotifyConnected {
                    Button("Spotify") { store.connectSpotify() }
                        .font(.caption2.weight(.semibold))
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                }
            }
            ProgressView(value: store.trackProgress).tint(.green)
            HStack(spacing: 28) {
                Button { store.skipTrack(forward: false) } label: { Image(systemName: "backward.fill") }
                Button { store.togglePlayPause() } label: {
                    Image(systemName: store.isPlaying ? "pause.circle.fill" : "play.circle.fill").font(.system(size: 36))
                }
                Button { store.skipTrack(forward: true) } label: { Image(systemName: "forward.fill") }
            }
            .foregroundStyle(.white)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
    }
}

struct CalendarModuleView: View {
    @Environment(NotchyXStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(store.isID ? "MINGGU INI" : "THIS WEEK")
                .font(.caption2.weight(.semibold)).foregroundStyle(.white.opacity(0.6))
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    let active = i == store.activeDayIndex
                    VStack(spacing: 4) {
                        Text(store.days[i]).font(.caption2).foregroundStyle(.white.opacity(0.6))
                        Text("\(store.dates[i])")
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .frame(width: 26, height: 26)
                            .background(active ? Color.blue : Color.clear, in: Circle())
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .onTapGesture { store.activeDayIndex = i }
                }
            }
            Divider().overlay(.white.opacity(0.1))
            HStack(spacing: 8) {
                Circle().fill(.green).frame(width: 7, height: 7)
                if let next = store.todayAgenda.first {
                    Text((store.isID ? "Berikutnya: " : "Next: ") + "\(next.title), \(next.timeLabel)")
                        .font(.caption2).foregroundStyle(.white.opacity(0.8))
                } else {
                    Button(store.isID ? "Sinkronkan Kalender" : "Sync Calendar") { store.refreshCalendar() }
                        .font(.caption2)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
        .onAppear { store.refreshCalendar() }
    }
}

struct NotificationModuleView: View {
    @Environment(NotchyXStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(store.notifications.prefix(3)) { item in
                HStack(spacing: 10) {
                    Circle().fill(item.color).frame(width: 8, height: 8)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.sender).font(.caption.weight(.semibold)).foregroundStyle(.white)
                        Text(item.message).font(.caption2).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
                    }
                    Spacer()
                    Text(item.time).font(.caption2.monospacedDigit()).foregroundStyle(.white.opacity(0.5))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
    }
}

struct ShelfModuleView: View {
    @Environment(NotchyXStore.self) private var store
    @State private var draftText = ""

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                TextField(store.isID ? "Tempel teks / tautan..." : "Paste note / link...", text: $draftText)
                    .textFieldStyle(.plain).font(.caption).foregroundStyle(.white)
                    .padding(8).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                Button {
                    store.addShelfItem(draftText)
                    draftText = ""
                } label: {
                    Image(systemName: "plus.circle.fill").font(.title3).foregroundStyle(.blue)
                }
            }
            ForEach(store.shelfItems.prefix(3)) { item in
                HStack(spacing: 8) {
                    Image(systemName: item.type == "link" ? "link" : "doc.text").font(.caption).foregroundStyle(.orange)
                    Text(item.title).font(.caption).foregroundStyle(.white).lineLimit(1)
                    Spacer()
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
    }
}

struct WeatherModuleView: View {
    @Environment(NotchyXStore.self) private var store

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(store.weatherCity).font(.headline).foregroundStyle(.white)
                Text(store.isID ? "Cerah berawan" : "Partly cloudy").font(.caption).foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text("H \(store.weatherHigh)°  •  L \(store.weatherLow)°")
                    .font(.caption.monospacedDigit()).foregroundStyle(.white.opacity(0.75))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Image(systemName: "cloud.sun.fill").font(.system(size: 36)).symbolRenderingMode(.multicolor)
                Spacer()
                Text("\(store.weatherTemp)°")
                    .font(.system(size: 40, weight: .medium, design: .rounded)).monospacedDigit().foregroundStyle(.white)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
        .task { store.refreshWeather() }
    }
}

struct FocusModuleView: View {
    @Environment(NotchyXStore.self) private var store
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 12) {
            Text(store.isID ? "SESI FOKUS" : "FOCUS SESSION").font(.caption2.weight(.semibold)).foregroundStyle(.green)
            Text(store.formattedFocusTime)
                .font(.system(size: 42, weight: .semibold, design: .rounded)).monospacedDigit().foregroundStyle(.white)
            HStack(spacing: 16) {
                Button(store.focusRunning ? (store.isID ? "Jeda" : "Pause") : (store.isID ? "Mulai" : "Start")) {
                    store.focusRunning.toggle()
                }
                .buttonStyle(.borderedProminent).tint(.green)
                Button(store.isID ? "Reset" : "Reset") {
                    store.focusRunning = false
                    store.focusSecondsLeft = 25 * 60
                }
                .buttonStyle(.bordered).tint(.white)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
        .onReceive(timer) { _ in
            if store.focusRunning && store.focusSecondsLeft > 0 { store.focusSecondsLeft -= 1 }
        }
    }
}
