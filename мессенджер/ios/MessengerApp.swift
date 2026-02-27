import SwiftUI

@main
struct MessengerApp: App {
    @StateObject private var appTheme = AppTheme()
    @StateObject private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appTheme)
                .environmentObject(authViewModel)
        }
    }
}

