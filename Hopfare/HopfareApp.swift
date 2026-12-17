import SwiftUI

@main
struct HopfareApp: App {
    var body: some Scene {
        WindowGroup {
            HopfareView()
                .preferredColorScheme(.light)
                .tint(Style.ink)
        }
    }
}

enum Style {
    static let paper = Color(red: 0.98, green: 0.98, blue: 0.96)
    static let ink = Color(red: 0.09, green: 0.11, blue: 0.10)
    static let lime = Color(red: 0.79, green: 0.98, blue: 0.29)
    static let muted = Color(red: 0.45, green: 0.48, blue: 0.45)
}

struct PrimaryButton: View {
    let title: String
    var icon = "arrow.right"
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title).font(.system(size: 17, weight: .semibold))
                Spacer()
                Image(systemName: icon).font(.system(size: 18, weight: .semibold))
            }.padding(20).foregroundStyle(Style.ink)
                .background(Style.lime, in: RoundedRectangle(cornerRadius: 20))
        }.buttonStyle(.plain)
    }
}

struct LineBadge: View {
    var body: some View {
        Text("R").font(.system(size: 12, weight: .heavy)).frame(width: 24, height: 24)
            .background(Color(red: 1, green: 0.82, blue: 0.20), in: Circle())
    }
}
