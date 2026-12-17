import SwiftUI
import MapKit

private enum Screen: Int { case home, pickups, compare, journey, handoff }

struct HopfareView: View {
    @State private var screen: Screen = .home
    @State private var selected = Trip.best
    @State private var camera: MapCameraPosition = .region(Self.region)
    @State private var search = ""
    @State private var searching = false
    @State private var showInfo = false
    @State private var openError = false
    @Environment(\.openURL) private var openURL
    private static let region = MKCoordinateRegion(center: .init(latitude: 40.729, longitude: -73.997), span: .init(latitudeDelta: 0.060, longitudeDelta: 0.038))

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                map
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        bottomSheet(maxHeight: geometry.size.height * (screen == .compare ? 0.67 : 0.55))
                    }
                topBar.padding(.horizontal, 22).padding(.top, 10)
            }
            .background(Style.paper)
            .foregroundStyle(Style.ink)
        }
        .sheet(isPresented: $searching) { destinationSearch }
        .alert("A smarter way across town", isPresented: $showInfo) {
            Button("Got it", role: .cancel) {}
        } message: {
            Text("This beta previews a Union Square → DUMBO trip. Prices, journey times and subway paths are illustrative, not live quotes or directions. Uber confirms availability and the final fare before you book.")
        }
        .alert("Couldn’t open Uber", isPresented: $openError) {
            Button("OK", role: .cancel) {}
        } message: { Text("Open Uber and set your pickup to \(selected.name), with DUMBO, Brooklyn as your destination.") }
        .onAppear {
            if let value = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("-screen=") }),
               let raw = Int(value.replacingOccurrences(of: "-screen=", with: "")), let target = Screen(rawValue: raw) { screen = target }
        }
    }

    private var map: some View {
        Map(position: $camera) {
            if screen != .home {
                MapPolyline(coordinates: [Trip.origin, .init(latitude: 40.7305, longitude: -73.9926), .init(latitude: 40.7243, longitude: -73.9977), selected.coordinate])
                    .stroke(Style.ink, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                MapPolyline(coordinates: [selected.coordinate, .init(latitude: 40.713, longitude: -73.999), .init(latitude: 40.7075, longitude: -73.9895), Trip.destination])
                    .stroke(Color(red: 0.38, green: 0.55, blue: 0.22), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [5, 7]))
                ForEach(Trip.pickups) { pickup in
                    Annotation(pickup.name, coordinate: pickup.coordinate, anchor: .bottom) {
                        farePin(pickup)
                    }.annotationTitles(.hidden)
                }
                Annotation("DUMBO", coordinate: Trip.destination) {
                    Image(systemName: "flag.fill").font(.system(size: 15, weight: .bold))
                        .padding(12).foregroundStyle(.white).background(Style.ink, in: Circle())
                }.annotationTitles(.hidden)
            }
            Annotation("Starting point", coordinate: Trip.origin) {
                ZStack {
                    Circle().fill(Color.blue.opacity(0.12)).frame(width: 48, height: 48)
                    Circle().fill(.white).frame(width: 23, height: 23)
                    Circle().fill(Color.blue).frame(width: 15, height: 15)
                }
            }.annotationTitles(.hidden)
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll, showsTraffic: false))
        .mapControlVisibility(.hidden)
        .overlay(alignment: .bottomTrailing) {
            Button {
                withAnimation(.easeInOut) { camera = .region(Self.region) }
            } label: {
                Image(systemName: "location.fill").font(.system(size: 18)).padding(16)
                    .background(Style.paper, in: Circle())
                    .overlay(Circle().strokeBorder(.black.opacity(0.06)))
            }.accessibilityLabel("Recenter map").padding(18)
        }
        .ignoresSafeArea(edges: .top)
    }

    private func farePin(_ pickup: Pickup) -> some View {
        Button {
            withAnimation(.snappy) { selected = pickup }
        } label: {
            VStack(spacing: 0) {
                VStack(spacing: 3) {
                    if pickup.recommended {
                        Text("BEST PICKUP").font(.system(size: 8, weight: .heavy)).tracking(1)
                    }
                    HStack(spacing: 5) {
                        Image(systemName: "car.fill").font(.system(size: 11))
                        Text(Trip.money(pickup.uberCents)).font(.system(size: 18, weight: .bold, design: .rounded))
                    }
                }.padding(.horizontal, 12).padding(.vertical, 9)
                    .background(pickup.id == selected.id ? Style.lime : Style.paper, in: RoundedRectangle(cornerRadius: 13))
                    .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(Style.ink.opacity(pickup.id == selected.id ? 1 : 0.12), lineWidth: pickup.id == selected.id ? 2 : 1))
                Rectangle().fill(Style.ink).frame(width: 1.5, height: 12)
                Circle().fill(Style.paper).frame(width: 8, height: 8).overlay(Circle().stroke(Style.ink, lineWidth: 2))
            }.foregroundStyle(Style.ink)
        }.buttonStyle(.plain)
            .accessibilityLabel("\(pickup.name), Uber \(Trip.money(pickup.uberCents))\(pickup.recommended ? ", best pickup" : "")")
            .accessibilityIdentifier("pin-\(pickup.id)")
    }

    private var topBar: some View {
        HStack(alignment: .center) {
            if screen == .home {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.right").font(.system(size: 19, weight: .black)).padding(8).background(Style.lime, in: RoundedRectangle(cornerRadius: 11))
                    Text("hopfare").font(.system(size: 27, weight: .heavy)).tracking(-1.4)
                }
                Spacer()
                Button { showInfo = true } label: {
                    Image(systemName: "info").font(.system(size: 16, weight: .semibold)).frame(width: 42, height: 42).background(Style.paper, in: Circle())
                }.accessibilityLabel("About this beta")
            } else {
                Button {
                    withAnimation(.snappy) {
                        screen = screen == .handoff ? .journey : screen == .journey ? .pickups : screen == .compare ? .pickups : .home
                    }
                } label: {
                    Image(systemName: "arrow.left").font(.system(size: 18, weight: .semibold)).frame(width: 46, height: 46).background(Style.paper, in: Circle())
                }.accessibilityLabel("Back")
                HStack(spacing: 10) {
                    Circle().fill(Style.ink).frame(width: 7, height: 7)
                    Text("DUMBO, Brooklyn").font(.system(size: 15, weight: .semibold))
                    Spacer(minLength: 0)
                    Image(systemName: "mappin").font(.system(size: 14))
                }.padding(15).background(Style.paper, in: Capsule())
            }
        }
    }

    private func bottomSheet(maxHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            Capsule().fill(Style.ink.opacity(0.13)).frame(width: 32, height: 4).padding(.top, 10).padding(.bottom, 18)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch screen {
                    case .home: homeContent
                    case .pickups: pickupContent
                    case .compare: compareContent
                    case .journey: journeyContent
                    case .handoff: handoffContent
                    }
                }.padding(.horizontal, 24).padding(.bottom, 20)
            }.scrollIndicators(.hidden).fixedSize(horizontal: false, vertical: true)
                .frame(maxHeight: maxHeight)
        }
        .frame(maxWidth: .infinity)
        .background(Style.paper, in: UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30))
        .background(alignment: .bottom) { Style.paper.ignoresSafeArea(edges: .bottom).padding(.top, 30) }
    }

    private var homeContent: some View {
        Group {
            VStack(alignment: .leading, spacing: 8) {
                eyebrow("NEW YORK, REIMAGINED")
                Text("Same destination.\nSmarter pickup.").font(.system(size: 33, weight: .bold)).tracking(-1.4).fixedSize(horizontal: false, vertical: true)
            }
            Button { searching = true } label: {
                HStack {
                    Image(systemName: "magnifyingglass").font(.system(size: 20, weight: .semibold))
                    Text("Where to?").font(.system(size: 21, weight: .semibold))
                    Spacer()
                    Image(systemName: "arrow.right").font(.system(size: 19))
                }.padding(20).background(.white, in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.black.opacity(0.08)))
            }.buttonStyle(.plain)
            HStack(spacing: 12) {
                saved("Home", subtitle: "DUMBO", icon: "house")
                saved("Work", subtitle: "Set up", icon: "briefcase")
            }
            Button { showInfo = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkle").foregroundStyle(Style.ink)
                    Text("A little subway. A lot of savings.").font(.system(size: 13))
                    Spacer()
                    Text("DEMO").font(.system(size: 9, weight: .bold)).tracking(1).padding(5).background(.black.opacity(0.05), in: Capsule())
                }.foregroundStyle(Style.muted)
            }.buttonStyle(.plain)
        }
    }

    private func saved(_ title: String, subtitle: String, icon: String) -> some View {
        Button {
            if title == "Home" { screen = .pickups } else { searching = true }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon).font(.system(size: 18))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 14, weight: .semibold))
                    Text(subtitle).font(.system(size: 11)).foregroundStyle(Style.muted)
                }
                Spacer(minLength: 0)
            }.padding(15).frame(maxWidth: .infinity).background(.black.opacity(0.035), in: RoundedRectangle(cornerRadius: 17))
        }.buttonStyle(.plain)
    }

    private var pickupContent: some View {
        Group {
            HStack {
                Label(selected.recommended ? "THE SWEET SPOT" : "YOUR PICKUP", systemImage: "sparkle").font(.system(size: 10, weight: .bold)).tracking(1.4)
                Spacer()
                Text("Save \(Trip.money(selected.savingsCents))").font(.system(size: 12, weight: .semibold)).padding(.horizontal, 10).padding(.vertical, 7).background(Style.lime, in: Capsule())
            }
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Hop off at \(selected.name).").font(.system(size: 26, weight: .bold)).tracking(-1)
                    Text("Your Uber costs less from here.").font(.system(size: 14)).foregroundStyle(Style.muted)
                }
                Spacer(minLength: 0)
            }
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Text(Trip.money(selected.totalCents)).font(.system(size: 47, weight: .bold)).tracking(-2.5)
                Text("total est.").font(.system(size: 13)).foregroundStyle(Style.muted)
                Spacer()
                Text("\(selected.minutes) min").font(.system(size: 16, weight: .semibold))
            }
            HStack(spacing: 8) {
                LineBadge()
                Text(Trip.money(Trip.subwayCents)).font(.system(size: 13, weight: .medium))
                Image(systemName: "plus").font(.system(size: 10)).foregroundStyle(Style.muted)
                Image(systemName: "car.fill").font(.system(size: 13))
                Text(Trip.money(selected.uberCents)).font(.system(size: 13, weight: .medium))
                Spacer()
                Button("Compare") { screen = .compare }.font(.system(size: 13, weight: .semibold)).underline()
            }
            PrimaryButton(title: "Let’s hop", action: { screen = .journey })
            footnote("Sample fares · Tap a station to explore pickups")
        }
    }

    private var compareContent: some View {
        Group {
            eyebrow("YOUR TRIP, YOUR CALL")
            Text("A smarter trade-off.").font(.system(size: 29, weight: .bold)).tracking(-1)
            Text("A few more minutes. More money for you.").font(.system(size: 14)).foregroundStyle(Style.muted)
            VStack(spacing: 10) {
                ForEach(Trip.pickups.filter { $0.stops > 0 }.sorted { $0.totalCents < $1.totalCents }) { pickup in
                    Button { selected = pickup } label: {
                        HStack(spacing: 12) {
                            Image(systemName: selected.id == pickup.id ? "largecircle.fill.circle" : "circle").font(.system(size: 21))
                            VStack(alignment: .leading, spacing: 5) {
                                Text(pickup.name).font(.system(size: 16, weight: .semibold))
                                Text("\(pickup.minutes) min · Subway + Uber").font(.system(size: 12)).foregroundStyle(Style.muted)
                            }
                            Spacer()
                            Text(Trip.money(pickup.totalCents)).font(.system(size: 22, weight: .bold)).tracking(-0.8)
                        }.padding(16).background(selected.id == pickup.id ? Style.lime.opacity(0.25) : .white, in: RoundedRectangle(cornerRadius: 18))
                            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(selected.id == pickup.id ? Style.ink : .black.opacity(0.08)))
                    }.buttonStyle(.plain)
                }
                HStack {
                    Label("Uber all the way", systemImage: "car.fill").font(.system(size: 14))
                    Spacer()
                    Text(Trip.money(Trip.directCents)).font(.system(size: 19, weight: .semibold))
                }.foregroundStyle(Style.muted).padding(16)
            }
            PrimaryButton(title: "Use this pickup", action: { screen = .pickups })
            footnote("Illustrative estimates, including a $3.00 subway fare")
        }
    }

    private var journeyContent: some View {
        Group {
            HStack {
                eyebrow("YOUR HOP, STEP BY STEP")
                Spacer()
                Text("\(selected.minutes) min").font(.system(size: 13, weight: .semibold))
            }
            Text("Next stop: savings.").font(.system(size: 29, weight: .bold)).tracking(-1)
            VStack(spacing: 0) {
                step("figure.walk", title: "Start at Union Square", detail: "14 St–Union Sq station", last: false)
                step("tram.fill", title: selected.stops == 0 ? "Stay at Union Square" : "Take the R to \(selected.name)", detail: selected.stops == 0 ? "Your pickup is here" : "Downtown · \(selected.stops) stops · \(Trip.money(Trip.subwayCents))", last: false)
                step("car.fill", title: "Uber to DUMBO", detail: "From \(selected.name) · \(Trip.money(selected.uberCents)) est.", last: true)
            }
            PrimaryButton(title: "I’m at \(selected.name)", icon: "checkmark", action: { screen = .handoff })
            footnote("Demo itinerary · Check MTA service before traveling")
        }
    }

    private func step(_ icon: String, title: String, detail: String, last: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 17)).frame(width: 40, height: 40).background(.white, in: RoundedRectangle(cornerRadius: 13))
                if !last { Rectangle().fill(Style.ink.opacity(0.16)).frame(width: 1, height: 25) }
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 16, weight: .semibold))
                Text(detail).font(.system(size: 12)).foregroundStyle(Style.muted)
            }.padding(.top, 4)
            Spacer(minLength: 0)
        }
    }

    private var handoffContent: some View {
        Group {
            Label("THE LAST LITTLE HOP", systemImage: "flag.checkered").font(.system(size: 10, weight: .bold)).tracking(1.5)
            Text("You’re in the\nright place.").font(.system(size: 34, weight: .bold)).tracking(-1.3)
            HStack {
                VStack(alignment: .leading, spacing: 7) {
                    Text("\(selected.name) → DUMBO").font(.system(size: 15, weight: .semibold))
                    Text("UberX · Estimated ride fare").font(.system(size: 12)).foregroundStyle(Style.muted)
                }
                Spacer()
                Text(Trip.money(selected.uberCents)).font(.system(size: 33, weight: .bold)).tracking(-1.5)
            }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 18))
            HStack(spacing: 10) {
                Image(systemName: "sparkle")
                Text("\(Trip.money(selected.savingsCents)) saved. Nice move.").font(.system(size: 15, weight: .medium))
            }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(Style.lime.opacity(0.3), in: RoundedRectangle(cornerRadius: 16))
            PrimaryButton(title: "Continue in Uber", icon: "arrow.up.right") {
                openURL(Trip.uberURL(for: selected)) { accepted in if !accepted { openError = true } }
            }
            footnote("Confirm your pickup and final fare in Uber. No ride booked yet.")
            Button("Plan another hop") { screen = .home; selected = Trip.best }.font(.system(size: 13, weight: .semibold)).frame(maxWidth: .infinity)
        }
    }

    private var destinationSearch: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                Text("Where are we headed?").font(.system(size: 29, weight: .bold)).tracking(-1)
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Search demo destinations", text: $search).autocorrectionDisabled()
                }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 16))
                eyebrow("TRY YOUR FIRST HOP")
                if search.isEmpty || "dumbo brooklyn home".contains(search.lowercased()) {
                    Button {
                        searching = false
                        search = ""
                        screen = .pickups
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "mappin.and.ellipse").font(.system(size: 22)).frame(width: 48, height: 48).background(Style.lime, in: RoundedRectangle(cornerRadius: 15))
                            VStack(alignment: .leading, spacing: 5) {
                                Text("DUMBO, Brooklyn").font(.system(size: 17, weight: .semibold))
                                Text("From Union Square · Demo trip").font(.system(size: 13)).foregroundStyle(Style.muted)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                    }.buttonStyle(.plain)
                } else {
                    ContentUnavailableView("More destinations soon", systemImage: "map", description: Text("This beta includes a trip to DUMBO. Search for DUMBO to explore it."))
                }
                Spacer()
                footnote("Live destination search and fare estimates are coming next.")
            }.padding(24).background(Style.paper)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { searching = false } } }
        }.presentationDragIndicator(.visible)
    }

    private func eyebrow(_ text: String) -> some View {
        Text(text).font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(Style.muted)
    }
    private func footnote(_ text: String) -> some View {
        Text(text).font(.system(size: 10)).foregroundStyle(Style.muted).frame(maxWidth: .infinity).multilineTextAlignment(.center)
    }
}

#Preview { HopfareView() }
