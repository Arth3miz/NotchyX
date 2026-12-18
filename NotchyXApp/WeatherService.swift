import Foundation
import CoreLocation

struct WeatherResult {
    let city: String; let tempC: Int; let highC: Int; let lowC: Int; let isDay: Bool; let weatherCode: Int
}

private struct OpenMeteoResponse: Decodable {
    struct Current: Decodable {
        let temperature2m: Double; let isDay: Int; let weatherCode: Int
        enum CodingKeys: String, CodingKey { case temperature2m = "temperature_2m"; case isDay = "is_day"; case weatherCode = "weather_code" }
    }
    struct Daily: Decodable {
        let temperature2mMax: [Double]; let temperature2mMin: [Double]
        enum CodingKeys: String, CodingKey { case temperature2mMax = "temperature_2m_max"; case temperature2mMin = "temperature_2m_min" }
    }
    let current: Current; let daily: Daily
}

@MainActor
final class WeatherService: NSObject, CLLocationManagerDelegate {
    static let shared = WeatherService()
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation, Error>?

    override init() { super.init(); manager.delegate = self; manager.desiredAccuracy = kCLLocationAccuracyKilometer }

    func fetchWeather() async throws -> WeatherResult {
        let loc = try await requestLocation()
        var comps = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        comps.queryItems = [
            .init(name: "latitude", value: "\(loc.coordinate.latitude)"),
            .init(name: "longitude", value: "\(loc.coordinate.longitude)"),
            .init(name: "current", value: "temperature_2m,is_day,weather_code"),
            .init(name: "daily", value: "temperature_2m_max,temperature_2m_min"),
            .init(name: "timezone", value: "auto")
        ]
        let (data, _) = try await URLSession.shared.data(from: comps.url!)
        let decoded = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
        let city = (try? await CLGeocoder().reverseGeocodeLocation(loc))?.first?.locality ?? "Local"
        return WeatherResult(
            city: city,
            tempC: Int(decoded.current.temperature2m.rounded()),
            highC: Int((decoded.daily.temperature2mMax.first ?? decoded.current.temperature2m).rounded()),
            lowC: Int((decoded.daily.temperature2mMin.first ?? decoded.current.temperature2m).rounded()),
            isDay: decoded.current.isDay == 1,
            weatherCode: decoded.current.weatherCode
        )
    }

    private func requestLocation() async throws -> CLLocation {
        if manager.authorizationStatus == .notDetermined { manager.requestWhenInUseAuthorization() }
        return try await withCheckedThrowingContinuation { cont in self.continuation = cont; manager.requestLocation() }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.first { continuation?.resume(returning: loc); continuation = nil }
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        continuation?.resume(throwing: error); continuation = nil
    }
}