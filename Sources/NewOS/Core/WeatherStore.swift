import Foundation
import CoreLocation
import Combine

/// A live weather snapshot from Open-Meteo for the phone's location.
struct WeatherSnapshot: Equatable {
    var temperature: Double
    var apparent: Double
    var humidity: Int
    var wind: Double
    var precipitation: Double
    var code: Int
    var isDay: Bool
    var high: Double
    var low: Double
    var place: String
    var daily: [WeatherDay]
    var hourly: [WeatherHour]
}

struct WeatherDay: Identifiable, Equatable {
    var id: Date { date }
    var date: Date
    var code: Int
    var high: Double
    var low: Double
}

struct WeatherHour: Identifiable, Equatable {
    var id: Date { date }
    var date: Date
    var temperature: Double
    var code: Int
}

final class WeatherStore: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var snapshot: WeatherSnapshot?
    @Published var isLoading = false
    @Published var error: String?
    @Published var placeName = "Current Location"

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var lastLocation: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Asks for location when needed, then loads the forecast.
    func load() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            error = "Location is off. Turn it on in Settings to see local weather."
        @unknown default:
            break
        }
    }

    /// Loads only when location is already allowed. Used by the Home Screen widget.
    func loadIfAuthorized() {
        let status = manager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func refresh() {
        if let location = lastLocation {
            fetch(location)
        } else {
            load()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            error = "Location is off. Turn it on in Settings to see local weather."
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastLocation = location
        geocoder.reverseGeocodeLocation(location) { [weak self] places, _ in
            guard let self = self, let place = places?.first else { return }
            let name = place.locality ?? place.administrativeArea ?? "Current Location"
            DispatchQueue.main.async { self.placeName = name }
        }
        fetch(location)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        self.error = "Could not get your location."
    }

    private func fetch(_ location: CLLocation) {
        isLoading = true
        error = nil
        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=7"
        guard let url = URL(string: urlString) else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                if let error = error {
                    self.error = error.localizedDescription
                    return
                }
                guard let data = data else {
                    self.error = "No weather data."
                    return
                }
                do {
                    let decoded = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
                    self.snapshot = decoded.snapshot(place: self.placeName)
                } catch {
                    self.error = "Could not read the weather data."
                }
            }
        }.resume()
    }
}

private struct OpenMeteoResponse: Decodable {
    struct Current: Decodable {
        let time: String
        let temperature_2m: Double
        let relative_humidity_2m: Int
        let apparent_temperature: Double
        let is_day: Int
        let precipitation: Double
        let weather_code: Int
        let wind_speed_10m: Double
    }

    struct Daily: Decodable {
        let time: [String]
        let weather_code: [Int]
        let temperature_2m_max: [Double]
        let temperature_2m_min: [Double]
    }

    struct Hourly: Decodable {
        let time: [String]
        let temperature_2m: [Double]
        let weather_code: [Int]
    }

    let current: Current
    let daily: Daily
    let hourly: Hourly

    func snapshot(place: String) -> WeatherSnapshot {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        var days: [WeatherDay] = []
        for index in daily.time.indices {
            guard index < daily.weather_code.count,
                  index < daily.temperature_2m_max.count,
                  index < daily.temperature_2m_min.count,
                  let date = formatter.date(from: daily.time[index]) else { continue }
            days.append(WeatherDay(date: date,
                                   code: daily.weather_code[index],
                                   high: daily.temperature_2m_max[index],
                                   low: daily.temperature_2m_min[index]))
        }
        let hourFormatter = DateFormatter()
        hourFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        let anchor = String(current.time.prefix(13)) + ":00"
        var hours: [WeatherHour] = []
        if let start = hourly.time.firstIndex(where: { $0 >= anchor }) {
            let end = min(start + 8, hourly.time.count)
            if start < end {
                for index in start..<end {
                    guard index < hourly.temperature_2m.count,
                          index < hourly.weather_code.count,
                          let date = hourFormatter.date(from: hourly.time[index]) else { continue }
                    hours.append(WeatherHour(date: date,
                                             temperature: hourly.temperature_2m[index],
                                             code: hourly.weather_code[index]))
                }
            }
        }
        return WeatherSnapshot(temperature: current.temperature_2m,
                               apparent: current.apparent_temperature,
                               humidity: current.relative_humidity_2m,
                               wind: current.wind_speed_10m,
                               precipitation: current.precipitation,
                               code: current.weather_code,
                               isDay: current.is_day == 1,
                               high: days.first?.high ?? current.temperature_2m,
                               low: days.first?.low ?? current.temperature_2m,
                               place: place,
                               daily: days,
                               hourly: hours)
    }
}

enum WeatherCode {
    static func text(_ code: Int) -> String {
        switch code {
        case 0: return "Clear"
        case 1: return "Mostly Clear"
        case 2: return "Partly Cloudy"
        case 3: return "Cloudy"
        case 45, 48: return "Fog"
        case 51, 53, 55: return "Drizzle"
        case 56, 57: return "Freezing Drizzle"
        case 61, 63, 65: return "Rain"
        case 66, 67: return "Freezing Rain"
        case 71, 73, 75: return "Snow"
        case 77: return "Snow Grains"
        case 80, 81, 82: return "Showers"
        case 85, 86: return "Snow Showers"
        case 95: return "Thunderstorm"
        case 96, 99: return "Thunderstorm with Hail"
        default: return "Weather"
        }
    }

    static func symbol(_ code: Int, isDay: Bool) -> String {
        switch code {
        case 0: return isDay ? "sun.max.fill" : "moon.stars.fill"
        case 1, 2: return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51, 53, 55, 56, 57: return "cloud.drizzle.fill"
        case 61, 63, 65, 66, 67, 80, 81, 82: return "cloud.rain.fill"
        case 71, 73, 75, 77, 85, 86: return "cloud.snow.fill"
        case 95, 96, 99: return "cloud.bolt.rain.fill"
        default: return "cloud.fill"
        }
    }
}
