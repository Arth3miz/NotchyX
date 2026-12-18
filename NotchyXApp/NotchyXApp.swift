import SwiftUI

@main
struct NotchyXApp: App {
    @State private var store = NotchyXStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .preferredColorScheme(.dark)
        }
    }
}
