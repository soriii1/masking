import SwiftUI

@main struct MyApp: App {
    var body: some Scene {
        MenuBarExtra("마스킹", systemImage: "note.text") {
            ContentView()
                .frame(width: 300, height: 200)
        }
        .menuBarExtraStyle(.window)
    }
}
