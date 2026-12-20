import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<9: return "早上好"
        case 9..<12: return "上午好"
        case 12..<14: return "中午好"
        case 14..<18: return "下午好"
        default: return "晚上好"
        }
    }

    private var dateText: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEEE"
        return f.string(from: Date())
    }

    private let quickEntries: [(String, String, ServiceDestination)] = [
        ("智慧运动", "figure.run", .run),
        ("实习", "briefcase.fill", .web(title: "教务处", url: "https://dean.aiit.edu.cn")),
        ("课表查询", "calendar.badge.clock", .schedule),
        ("素质学分", "medal.fill", .credits),
        ("教学评测", "list.clipboard.fill", .web(title: "教务处", url: "https://dean.aiit.edu.cn")),
        ("考试成绩", "a.square.fill", .grades),
        ("学工在线", "person.2.fill", .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
        ("一卡通", "creditcard.fill", .card),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    loginCard
                    todayCard
                    quickGrid
                    memoCard
                    todoCard
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(dateText).font(.subheadline).foregroundStyle(.secondary)
            Text("\(greeting)，\(store.profile.name)")
                .font(.largeTitle.bold()).foregroundStyle(Theme.ink)
            Text("\(store.profile.school) · \(store.profile.className)")
                .font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var loginCard: some View {
        NavigationLink {
            WebPageView(title: "学校账号登录", urlString: "https://in.aiit.edu.cn/")
        } label: {
            GlassCard {
                HStack(spacing: 14) {
                    IconBadge(icon: "person.crop.circle.fill", size: 54)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("学校账号登录")
                                .font(.headline).foregroundStyle(Theme.ink)
                            SourceTag(isLocal: false)
                        }
                        Text("登录信息门户后，可用服务大厅、课表、成绩等官方服务。账号密码在官方页面输入，App 不收集保存，登录状态由官方网页保持。")
                            .font(.subheadline).foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var todayCard: some View {
        let today = store.courses(on: AppStore.todayWeekday)
        return GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("今日课程", systemImage: "book.fill")
                        .font(.headline).foregroundStyle(Theme.ink)
                    Spacer()
                    Text(Fmt.weekdayNames[AppStore.todayWeekday - 1])
                        .font(.footnote).foregroundStyle(.secondary)
                }
                if today.isEmpty {
                    Text("今天没有课，好好休息，或者去跑一圈。")
                        .font(.subheadline).foregroundStyle(.secondary)
                } else {
                    ForEach(today) { course in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(course.start).font(.subheadline.bold())
                                Text(course.end).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(width: 48, alignment: .leading)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Theme.accent).frame(width: 4, height: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(course.name).font(.subheadline.weight(.semibold))
                                Text(course.place).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                }
                NavigationLink {
                    ScheduleView()
                } label: {
                    Label("查看完整课表", systemImage: "calendar")
                        .font(.subheadline.weight(.medium))
                }
                .buttonStyle(.glass)
            }
        }
    }

    private var quickGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "快捷入口")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 16) {
                ForEach(quickEntries, id: \.0) { entry in
                    NavigationLink {
                        DestinationView(item: ServiceItem(
                            category: "快捷", name: entry.0, icon: entry.1, destination: entry.2))
                    } label: {
                        VStack(spacing: 8) {
                            IconBadge(icon: entry.1, size: 54)
                            Text(entry.0).font(.caption).foregroundStyle(Theme.ink)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 10, y: 3)
        }
    }

    private var memoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "课程备忘", trailing: "12月21日–27日课表")
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    memoRow(icon: "sunrise.fill", text: "早读 周一至周五 07:40 · A5 N203（07:10 出发）")
                    Divider()
                    memoRow(icon: "moon.fill", text: "晚自习 周日至周四 19:00 · 周一/三 A6 N301，周日/二/四 A5 N203")
                    Divider()
                    memoRow(icon: "exclamationmark.circle.fill",
                            text: "12月22日学院批假一整天，09:00 体育馆三楼彩排集合")
                }
            }
        }
    }

    private func memoRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(Theme.accent).frame(width: 22)
            Text(text).font(.subheadline).foregroundStyle(Theme.ink)
            Spacer()
        }
    }

    private var todoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionTitle(title: "待办事务")
                NavigationLink("全部") { TodosView() }
                    .font(.subheadline)
            }
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    if store.upcomingTodos.isEmpty {
                        Text("没有待办事项，添加一条吧。")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    ForEach(Array(store.upcomingTodos.prefix(5))) { todo in
                        HStack(spacing: 12) {
                            Button {
                                toggle(todo)
                            } label: {
                                Image(systemName: todo.done ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(todo.done ? Color.green : Color.secondary)
                                    .font(.title3)
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(todo.title).font(.subheadline.weight(.medium))
                                    .foregroundStyle(Theme.ink)
                                if !todo.detail.isEmpty {
                                    Text(todo.detail).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            if let due = todo.due {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(Fmt.countdown(to: due))
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Theme.accent)
                                    Text(Fmt.dateTime(due))
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                        }
                        if todo.id != store.upcomingTodos.prefix(5).last?.id { Divider() }
                    }
                }
            }
        }
    }

    private func toggle(_ todo: TodoItem) {
        if let i = store.todos.firstIndex(where: { $0.id == todo.id }) {
            store.todos[i].done.toggle()
        }
    }
}
