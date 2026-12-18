import SwiftUI
import Observation

enum AppLang: String, CaseIterable {
    case en = "EN"
    case id = "ID"
}

struct NotchyXNotification: Identifiable {
    let id = UUID()
    let sender: String
    let message: String
    let time: String
    let color: Color
}

@MainActor
@Observable
final class NotchyXStore {
    var lang: AppLang = .id

    var isPlaying: Bool = true
    var trackTitle: String = "Midnight Lo-Fi"
    var trackArtist: String = "NotchyX Audio"
    var trackProgress: Double = 0.42
    var artworkURL: URL?
    var spotifyConnected: Bool = false
    var spotifyStatusMessage: String?
    @ObservationIgnored private var pollingTask: Task<Void, Never>?

    let days = ["M", "T", "W", "T", "F", "S", "S"]
    let dates = [14, 15, 16, 17, 18, 19, 20]
    var activeDayIndex: Int = 4
    var todayAgenda: [CalendarAgendaItem] = []
    var calendarGranted: Bool = false

    var notifications: [NotchyXNotification] = [
        .init(sender: "Team", message: "Design review at 13:30", time: "2m", color: .blue),
        .init(sender: "Calendar", message: "Weekly sync in 30 mins", time: "15m", color: .green),
        .init(sender: "System", message: "Shelf synced", time: "1h", color: .orange)
    ]

    var shelfItems: [SharedShelfItem] = ShelfSharedStore.load()

    var weatherCity: String = "Banda Aceh"
    var weatherTemp: Int = 30
    var weatherHigh: Int = 32
    var weatherLow: Int = 24

    var focusSecondsLeft: Int = 25 * 60
    var focusRunning: Bool = false

    var isID: Bool { lang == .id }

    var formattedFocusTime: String {
        let m = focusSecondsLeft / 60
        let s = focusSecondsLeft % 60
        return String(format: "%02d:%02d", m, s)
    }

    init() {
        Task { @MainActor in
            self.spotifyConnected = SpotifyService.shared.isConnected
            self.calendarGranted = (CalendarService.shared.authorizationStatus == .fullAccess)
        }
    }

    func addShelfItem(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let kind = trimmed.hasPrefix("http") ? "link" : "note"
        ShelfSharedStore.append(title: trimmed, type: kind)
        shelfItems = ShelfSharedStore.load()
    }

    func connectSpotify() {
        Task { @MainActor in
            do {
                try await SpotifyService.shared.connect()
                spotifyConnected = true
                spotifyStatusMessage = nil
                await syncSpotifyNowPlaying()
                startSpotifyPolling()
            } catch {
                spotifyStatusMessage = error.localizedDescription
            }
        }
    }

    func startSpotifyPolling() {
        pollingTask?.cancel()
        pollingTask = Task { @MainActor in
            while !Task.isCancelled {
                await syncSpotifyNowPlaying()
                try? await Task.sleep(for: .seconds(5))
            }
        }
    }

    func syncSpotifyNowPlaying() async {
        guard spotifyConnected else { return }
        do {
            guard let current = try await SpotifyService.shared.fetchCurrentlyPlaying(),
                  let track = current.item else { return }
            isPlaying = current.isPlaying
            trackTitle = track.name
            trackArtist = track.artists.map(\.name).joined(separator: ", ")
            if track.durationMs > 0 {
                trackProgress = min(max(Double(current.progressMs ?? 0) / Double(track.durationMs), 0), 1)
            }
            if let urlString = track.album.images.first?.url {
                artworkURL = URL(string: urlString)
            }
        } catch {
            spotifyStatusMessage = error.localizedDescription
        }
    }

    func togglePlayPause() {
        let nextPlaying = !isPlaying
        isPlaying = nextPlaying
        Task { @MainActor in
            await SpotifyService.shared.sendPlaybackCommand(nextPlaying ? "play" : "pause", method: "PUT")
            try? await Task.sleep(for: .milliseconds(400))
            await syncSpotifyNowPlaying()
        }
    }

    func skipTrack(forward: Bool) {
        Task { @MainActor in
            await SpotifyService.shared.sendPlaybackCommand(forward ? "next" : "previous", method: "POST")
            try? await Task.sleep(for: .milliseconds(500))
            await syncSpotifyNowPlaying()
        }
    }

    func refreshCalendar() {
        Task { @MainActor in
            if !calendarGranted {
                calendarGranted = await CalendarService.shared.requestAccess()
            }
            guard calendarGranted else { return }
            todayAgenda = CalendarService.shared.fetchTodayAgenda()
        }
    }

    func refreshWeather() {
        Task { @MainActor in
            guard let result = try? await WeatherService.shared.fetchWeather() else { return }
            weatherCity = result.city
            weatherTemp = result.tempC
            weatherHigh = result.highC
            weatherLow = result.lowC
        }
    }
}
