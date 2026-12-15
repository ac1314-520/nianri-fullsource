import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("首页", systemImage: "house") }
            AnniversaryListView()
                .tabItem { Label("纪念日", systemImage: "calendar") }
            DiaryView()
                .tabItem { Label("手帐", systemImage: "book.closed") }
            MemoriesView()
                .tabItem { Label("回忆", systemImage: "photo.on.rectangle.angled") }
            SettingsView()
                .tabItem { Label("我的", systemImage: "person.crop.circle") }
        }
    }
}
