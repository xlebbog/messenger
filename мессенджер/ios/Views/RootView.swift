import SwiftUI

struct RootView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isAuthorized {
                MainTabView()
            } else {
                AuthFlowView()
            }
        }
    }
}

