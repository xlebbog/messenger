import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var theme: AppTheme

    var body: some View {
        TabView {
            ChatsListView()
                .tabItem {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                    Text("Чаты")
                }

            CallsListView()
                .tabItem {
                    Image(systemName: "phone.fill")
                    Text("Звонки")
                }

            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Настройки")
                }
        }
        .accentColor(theme.colors.primarySoft)
    }
}

