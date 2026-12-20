import SwiftUI

/// 根界面：iOS 26 原生 Tab API，真液态玻璃底栏
struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(value: 0) {
                HomeView()
            } label: {
                Label("首页", systemImage: "house.fill")
            }
            Tab(value: 1) {
                ServicesView()
            } label: {
                Label("服务", systemImage: "square.grid.2x2.fill")
            }
            Tab(value: 2) {
                NewsView()
            } label: {
                Label("资讯", systemImage: "newspaper.fill")
            }
            Tab(value: 3) {
                ScheduleView()
            } label: {
                Label("课表", systemImage: "calendar")
            }
            Tab(value: 4) {
                ProfileView()
            } label: {
                Label("我的", systemImage: "person.crop.circle.fill")
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

/// 服务条目 -> 真实页面（本地功能或官方网页）
struct DestinationView: View {
    var item: ServiceItem
    @ViewBuilder var body: some View {
        switch item.destination {
        case .run: RunView()
        case .grades: GradesView()
        case .credits: CreditsView()
        case .card: CardView()
        case .schedule: ScheduleView()
        case .todos: TodosView()
        case .web(let title, let url): WebPageView(title: title, urlString: url)
        }
    }
}
