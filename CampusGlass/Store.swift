import Foundation
import UserNotifications

/// 全局本地数据仓库：UserDefaults + JSON 持久化，首次启动写入种子数据。
final class AppStore: ObservableObject {
    @Published var courses: [Course] { didSet { save(courses, "courses") } }
    @Published var todos: [TodoItem] { didSet { save(todos, "todos") } }
    @Published var runs: [RunRecord] { didSet { save(runs, "runs") } }
    @Published var grades: [GradeRecord] { didSet { save(grades, "grades") } }
    @Published var credits: [CreditRecord] { didSet { save(credits, "credits") } }
    @Published var cardTxns: [CardTxn] { didSet { save(cardTxns, "cardTxns") } }
    @Published var profile: Profile { didSet { save(profile, "profile") } }
    @Published var settings: AppSettings { didSet { save(settings, "settings") } }

    init() {
        courses = Self.load("courses") ?? Seed.courses
        todos = Self.load("todos") ?? Seed.todos
        runs = Self.load("runs") ?? []
        grades = Self.load("grades") ?? []
        credits = Self.load("credits") ?? []
        cardTxns = Self.load("cardTxns") ?? []
        profile = Self.load("profile") ?? Profile()
        settings = Self.load("settings") ?? AppSettings()
    }

    private func save<T: Encodable>(_ value: T, _ key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: "campusglass." + key)
        }
    }

    private static func load<T: Decodable>(_ key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: "campusglass." + key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    // MARK: 派生数据

    /// 今天是周几（1=周一 ... 7=周日）
    static var todayWeekday: Int {
        let w = Calendar.current.component(.weekday, from: Date()) // 1=周日
        return w == 1 ? 7 : w - 1
    }

    func courses(on weekday: Int) -> [Course] {
        courses.filter { $0.weekday == weekday }.sorted { $0.start < $1.start }
    }

    var upcomingTodos: [TodoItem] {
        todos.filter { !$0.done }
            .sorted { ($0.due ?? .distantFuture) < ($1.due ?? .distantFuture) }
    }

    var totalRunKm: Double { runs.reduce(0) { $0 + $1.distanceMeters } / 1000 }
    var totalCredits: Double { credits.reduce(0) { $0 + $1.points } }
    var cardBalance: Double { cardTxns.reduce(0) { $0 + $1.amount } }

    var averageScore: Double {
        guard !grades.isEmpty else { return 0 }
        return grades.reduce(0) { $0 + $1.score } / Double(grades.count)
    }

    /// 4.0 制绩点（本地估算，按学分加权）
    var gpa: Double {
        let totalCredit = grades.reduce(0) { $0 + $1.credit }
        guard totalCredit > 0 else { return 0 }
        let weighted = grades.reduce(0) { $0 + Self.point(for: $1.score) * $1.credit }
        return weighted / totalCredit
    }

    static func point(for score: Double) -> Double {
        switch score {
        case 90...: return 4.0
        case 85..<90: return 3.7
        case 82..<85: return 3.3
        case 78..<82: return 3.0
        case 75..<78: return 2.7
        case 72..<75: return 2.3
        case 68..<72: return 2.0
        case 64..<68: return 1.5
        case 60..<64: return 1.0
        default: return 0
        }
    }

    // MARK: 本地通知（早读 / 晚自习提醒）

    func refreshReminders() {
        let center = UNUserNotificationCenter.current()
        let ids = (1...7).flatMap { ["morning-\($0)", "evening-\($0)"] }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        guard settings.morningReminder || settings.eveningReminder else { return }
        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            guard granted, let self else { return }
            // Calendar weekday: 1=周日 2=周一 ... 7=周六
            if self.settings.morningReminder {
                for weekday in 2...6 { // 周一至周五 07:00，赶在 07:10 出发前
                    self.schedule(id: "morning-\(weekday)", weekday: weekday, hour: 7, minute: 0,
                                  title: "早读提醒", body: "07:40 早读在 A5 N203，07:10 左右出发，别迟到。")
                }
            }
            if self.settings.eveningReminder {
                for weekday in [1, 2, 3, 4, 5] { // 周日至周四 18:30
                    let room = (weekday == 2 || weekday == 4) ? "A6 N301" : "A5 N203"
                    self.schedule(id: "evening-\(weekday)", weekday: weekday, hour: 18, minute: 30,
                                  title: "晚自习提醒", body: "19:00 晚自习在 \(room)，提前准备好。")
                }
            }
        }
    }

    private func schedule(id: String, weekday: Int, hour: Int, minute: Int, title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        var comps = DateComponents()
        comps.weekday = weekday
        comps.hour = hour
        comps.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
