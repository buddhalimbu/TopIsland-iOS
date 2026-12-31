import SwiftUI

@main
struct TopIslandApp: App {
    @StateObject private var settings = IslandSettings()
    @StateObject private var island = IslandModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .environmentObject(island)
                .preferredColorScheme(.dark)
        }
    }
}
