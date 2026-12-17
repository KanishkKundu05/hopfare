import XCTest
@testable import Hopfare

final class TripTests: XCTestCase {
    func testRecommendationIncludesSubwayFare() {
        XCTAssertEqual(Trip.best.id, "canal")
        XCTAssertEqual(Trip.best.totalCents, 1540)
        XCTAssertEqual(Trip.best.savingsCents, 2300)
        for pickup in Trip.pickups {
            XCTAssertEqual(pickup.totalCents + pickup.savingsCents, Trip.directCents)
        }
    }
    func testHandoffUsesSelectedPickup() {
        for pickup in Trip.pickups {
            let components = URLComponents(url: Trip.uberURL(for: pickup), resolvingAgainstBaseURL: false)!
            let items = Dictionary(uniqueKeysWithValues: components.queryItems!.map { ($0.name, $0.value!) })
            XCTAssertEqual(components.host, "m.uber.com")
            XCTAssertEqual(items["pickup[latitude]"], "\(pickup.latitude)")
            XCTAssertEqual(items["pickup[nickname]"], pickup.name)
            XCTAssertEqual(items["dropoff[latitude]"], "\(Trip.destination.latitude)")
        }
    }
}
