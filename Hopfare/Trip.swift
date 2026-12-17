import Foundation
import CoreLocation

struct Pickup: Identifiable, Equatable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let uberCents: Int
    let minutes: Int
    let stops: Int
    let line: String
    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }
    var totalCents: Int { uberCents + Trip.subwayCents }
    var savingsCents: Int { Trip.directCents - totalCents }
    var recommended: Bool { id == "canal" }
}

enum Trip {
    // Illustrative scenario, deliberately isolated from future live fare services.
    static let subwayCents = 300
    static let directCents = 3840
    static let origin = CLLocationCoordinate2D(latitude: 40.7359, longitude: -73.9906)
    static let destination = CLLocationCoordinate2D(latitude: 40.7033, longitude: -73.9881)
    static let pickups: [Pickup] = [
        .init(id: "union", name: "14 St–Union Sq", latitude: 40.7359, longitude: -73.9906, uberCents: 2980, minutes: 28, stops: 0, line: "R"),
        .init(id: "prince", name: "Prince St", latitude: 40.7243, longitude: -73.9977, uberCents: 1860, minutes: 31, stops: 3, line: "R"),
        .init(id: "canal", name: "Canal St", latitude: 40.7195, longitude: -74.0018, uberCents: 1240, minutes: 34, stops: 4, line: "R"),
        .init(id: "city", name: "City Hall", latitude: 40.7133, longitude: -74.0069, uberCents: 1490, minutes: 39, stops: 5, line: "R")
    ]
    static var best: Pickup { pickups.min { $0.totalCents < $1.totalCents }! }
    static func money(_ cents: Int) -> String { String(format: "$%.2f", Double(cents) / 100) }
    static func uberURL(for pickup: Pickup) -> URL {
        var url = URLComponents(string: "https://m.uber.com/ul/")!
        url.queryItems = [
            .init(name: "action", value: "setPickup"),
            .init(name: "pickup[latitude]", value: "\(pickup.latitude)"),
            .init(name: "pickup[longitude]", value: "\(pickup.longitude)"),
            .init(name: "pickup[nickname]", value: pickup.name),
            .init(name: "dropoff[latitude]", value: "\(destination.latitude)"),
            .init(name: "dropoff[longitude]", value: "\(destination.longitude)"),
            .init(name: "dropoff[nickname]", value: "DUMBO, Brooklyn")
        ]
        return url.url!
    }
}
