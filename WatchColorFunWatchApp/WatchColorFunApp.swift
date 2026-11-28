import SwiftUI
import WatchColorCore

@main
struct WatchColorFunApp: App {
    @State private var appModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                GalleryView(appModel: appModel)
            }
        }
    }
}
