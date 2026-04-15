import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ScannerView()
                .tabItem {
                    Label("Scanner", systemImage: "sensor.tag.radiowaves.forward.fill")
                }

            SpiritsView()
                .tabItem {
                    Label("Spirits", systemImage: "book.closed.fill")
                }

            PentaclesView()
                .tabItem {
                    Label("Pentacles", systemImage: "star.circle.fill")
                }
        }
        .tint(GrimoireTheme.bloodRed)
        .background(GrimoireTheme.darkBg)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
