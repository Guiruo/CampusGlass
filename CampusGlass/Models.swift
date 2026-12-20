import Foundation

// MARK: - 本地数据模型（全部 Codable，存 UserDefaults）

struct Course: Identifiable, Codable, Hashable {
    var id = UUID()
    var weekday: Int          // 1=周一 ... 7=周日
    var name: String
    var start: String         // "10:25"
    var end: String           // "12:00"
    var place: String
    var note: String = ""
}

struct TodoItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var detail: String = ""
    var due: Date? = nil
    var done: Bool = false
}

struct RunRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var date: Date
    var distanceMeters: Double
    var durationSeconds: Int
}

struct GradeRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var course: String
    var score: Double
    var credit: Double
}

struct CreditRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var points: Double
    var date: Date
}

struct CardTxn: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var amount: Double        // 正数=充值，负数=消费
    var date: Date
}

struct Profile: Codable, Hashable {
    var name: String = "归若"
    var className: String = "计科2601班"
    var role: String = "学生会办公室委员"
    var school: String = "安徽信息工程学院"
}

struct AppSettings: Codable, Hashable {
    var runGoalKm: Double = 60
    var morningReminder: Bool = false
    var eveningReminder: Bool = false
}

// MARK: - 资讯

struct NewsItem: Identifiable, Hashable {
    var id: String { url }
    var title: String
    var source: String
    var dateText: String
    var url: String
    var category: String
}

enum NewsCategory: String, CaseIterable, Identifiable {
    case headlines = "学校要闻"
    case dynamics = "学校动态"
    case notices = "通知公告"
    case academic = "学术信息"
    var id: String { rawValue }
    var nodeID: Int {
        switch self {
        case .headlines: return 388
        case .dynamics: return 389
        case .notices: return 391
        case .academic: return 392
        }
    }
}

// MARK: - 服务目录

enum ServiceDestination: Hashable {
    case run
    case grades
    case credits
    case card
    case schedule
    case todos
    case web(title: String, url: String)
}

struct ServiceItem: Identifiable, Hashable {
    var id: String { category + name }
    var category: String
    var name: String
    var icon: String
    var destination: ServiceDestination
    var note: String = ""
    var isLocal: Bool {
        if case .web = destination { return false }
        return true
    }
}

enum Catalog {
    static let categories = ["官方入口", "学生事务", "生活服务", "教务教学", "资产财务"]

    static let services: [ServiceItem] = [
        // 官方入口（学校官网首页核实的官方站点，登录由本人在官方页面完成）
        .init(category: "官方入口", name: "学校账号登录", icon: "person.crop.circle.fill",
              destination: .web(title: "学校账号登录", url: "https://in.aiit.edu.cn/"),
              note: "信息门户统一身份认证；账号密码在官方页面输入，App 不收集保存"),
        .init(category: "官方入口", name: "教务系统", icon: "book.fill",
              destination: .web(title: "教务系统", url: "https://teach.aiit.edu.cn/sso/uaaclogin"),
              note: "官方课表/成绩查询；如加载失败，改从信息门户进入"),
        .init(category: "官方入口", name: "学生工作", icon: "person.2.fill",
              destination: .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
        .init(category: "官方入口", name: "图书系统", icon: "books.vertical.fill",
              destination: .web(title: "图书系统", url: "https://lib.aiit.edu.cn")),
        .init(category: "官方入口", name: "校园缴费", icon: "banknote.fill",
              destination: .web(title: "校园缴费", url: "http://xsjf.aiit.edu.cn:8081/CasLogin.aspx")),
        .init(category: "官方入口", name: "邮件系统", icon: "envelope.fill",
              destination: .web(title: "邮件系统", url: "http://mail.aiit.edu.cn")),
        .init(category: "官方入口", name: "校长信箱", icon: "tray.full.fill",
              destination: .web(title: "校长信箱",
                                url: "http://xzxx.aiit.edu.cn:8080/dist/#/homePage/index?siteSource=XXGW")),
        .init(category: "官方入口", name: "教务处", icon: "doc.text.fill",
              destination: .web(title: "教务处", url: "https://dean.aiit.edu.cn")),
        .init(category: "官方入口", name: "就业网", icon: "briefcase.fill",
              destination: .web(title: "就业信息网", url: "http://aiit.ahbys.com")),
        // 官方安小信 APK 内提取的 H5 入口（2026-12-20 实测连通，登录由本人在官方页面完成）
        .init(category: "官方入口", name: "安小信服务大厅", icon: "square.grid.2x2.fill",
              destination: .web(title: "服务大厅", url: "https://in.aiit.edu.cn/app-portal/"),
              note: "课表/成绩/一卡通等官方服务从这里进入"),
        .init(category: "官方入口", name: "安小信消息", icon: "message.fill",
              destination: .web(title: "消息", url: "https://in.aiit.edu.cn/app-portal/#/message")),
        .init(category: "官方入口", name: "智慧运动（官方）", icon: "figure.run",
              destination: .web(title: "智慧运动", url: "http://sports.aiit.edu.cn:8082/dist/"),
              note: "官方跑步/体测页面"),
        .init(category: "官方入口", name: "智慧实习（官方）", icon: "briefcase.fill",
              destination: .web(title: "智慧实习", url: "http://ims.aiit.edu.cn/dist/index.html"),
              note: "实习签到与双周报"),
        .init(category: "官方入口", name: "课堂考勤（官方）", icon: "checkmark.circle.fill",
              destination: .web(title: "课堂考勤", url: "https://kq.aiit.edu.cn")),
        .init(category: "官方入口", name: "报修申请", icon: "wrench.and.screwdriver.fill",
              destination: .web(title: "报修申请", url: "https://repair.aiit.edu.cn")),
        // 学生事务
        .init(category: "学生事务", name: "行为素质", icon: "checkmark.seal.fill",
              destination: .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
        .init(category: "学生事务", name: "第二课堂成绩单", icon: "doc.plaintext.fill",
              destination: .credits),
        .init(category: "学生事务", name: "学籍档案", icon: "folder.fill",
              destination: .web(title: "教务处", url: "https://dean.aiit.edu.cn")),
        .init(category: "学生事务", name: "社团活动", icon: "person.3.fill",
              destination: .web(title: "共青团工作", url: "https://youth.aiit.edu.cn")),
        .init(category: "学生事务", name: "劳动教育", icon: "hammer.fill",
              destination: .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
        .init(category: "学生事务", name: "学工在线", icon: "person.2.fill",
              destination: .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
        .init(category: "学生事务", name: "奖惩信息", icon: "rosette",
              destination: .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
        .init(category: "学生事务", name: "助学信息", icon: "heart.text.square.fill",
              destination: .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
        .init(category: "学生事务", name: "就业登记", icon: "briefcase.fill",
              destination: .web(title: "就业信息网", url: "http://aiit.ahbys.com")),
        .init(category: "学生事务", name: "智慧运动", icon: "figure.run",
              destination: .run),
        // 生活服务
        .init(category: "生活服务", name: "一卡通账本", icon: "creditcard.fill",
              destination: .card),
        .init(category: "生活服务", name: "待办与考试", icon: "checklist",
              destination: .todos),
        .init(category: "生活服务", name: "学校官网", icon: "building.columns.fill",
              destination: .web(title: "安徽信息工程学院", url: "https://www.aiit.edu.cn")),
        .init(category: "生活服务", name: "招生信息网", icon: "graduationcap.fill",
              destination: .web(title: "招生信息网", url: "http://zsxx.aiit.edu.cn")),
        // 教务教学
        .init(category: "教务教学", name: "课表查询", icon: "calendar",
              destination: .schedule),
        .init(category: "教务教学", name: "考试成绩", icon: "a.square.fill",
              destination: .grades),
        .init(category: "教务教学", name: "素质学分", icon: "medal.fill",
              destination: .credits),
        .init(category: "教务教学", name: "教学评测", icon: "list.clipboard.fill",
              destination: .web(title: "教务处", url: "https://dean.aiit.edu.cn")),
        .init(category: "教务教学", name: "实习", icon: "briefcase.fill",
              destination: .web(title: "智慧实习", url: "http://ims.aiit.edu.cn/dist/index.html"),
              note: "官方实习签到与双周报"),
        .init(category: "教务教学", name: "教务处", icon: "book.fill",
              destination: .web(title: "教务处", url: "https://dean.aiit.edu.cn")),
        // 资产财务
        .init(category: "资产财务", name: "一卡通余额", icon: "wallet.pass.fill",
              destination: .card),
        .init(category: "资产财务", name: "学费与财务", icon: "banknote.fill",
              destination: .web(title: "学校官网", url: "https://www.aiit.edu.cn")),
        .init(category: "资产财务", name: "奖学金", icon: "medal.fill",
              destination: .web(title: "学生工作", url: "https://students.aiit.edu.cn")),
    ]

    static let sampleNews: [NewsItem] = [
        .init(title: "我校参加中国民办教育协会高等教育数字化专业委员会第一届理事会",
              source: "教务处", dateText: "2025-04-21",
              url: "https://www.aiit.edu.cn/node/388", category: "学校要闻"),
        .init(title: "我校开展2024至2025学年春季学期期中教学检查工作",
              source: "教务处", dateText: "2025-04-18",
              url: "https://www.aiit.edu.cn/node/389", category: "学校动态"),
        .init(title: "青马逐梦传薪火 扬帆启航谱新章",
              source: "团委", dateText: "2025-04-17",
              url: "https://www.aiit.edu.cn/node/389", category: "学校动态"),
        .init(title: "毕业季 向未来 我校开展2025年“我与校长面对面”活动",
              source: "学校官网", dateText: "2025年",
              url: "https://www.aiit.edu.cn/node/388", category: "学校要闻"),
        .init(title: "体育课跑出“智慧”加速度",
              source: "中国教育报", dateText: "2025-12-30",
              url: "https://www.aiit.edu.cn/node/390", category: "通知公告"),
    ]
}

// MARK: - 种子数据（归若真实课表与期末安排）

enum Seed {
    static let courses: [Course] = [
        .init(weekday: 1, name: "计算机程序设计", start: "10:25", end: "12:00", place: "博思楼 A6 S404"),
        .init(weekday: 1, name: "高等数学（1）", start: "15:55", end: "17:30", place: "博雅楼 A1 N206"),
        .init(weekday: 2, name: "计算机程序设计", start: "08:30", end: "10:05", place: "博思楼 A6 S402",
              note: "12月22日学院批假一整天，不用去"),
        .init(weekday: 2, name: "思想道德与法治", start: "14:00", end: "15:35", place: "博文楼 A2 N406",
              note: "12月22日学院批假一整天，不用去"),
        .init(weekday: 3, name: "大学英语（1）", start: "08:30", end: "10:05", place: "博学楼 A3 S305"),
        .init(weekday: 4, name: "大学生写作与沟通", start: "14:00", end: "15:35", place: "博雅楼 A1 N303"),
        .init(weekday: 5, name: "线性代数 I", start: "10:25", end: "12:00", place: "博行楼 A5 N102"),
        .init(weekday: 5, name: "思想道德与法治", start: "14:00", end: "15:35", place: "博文楼 A2 N406"),
        .init(weekday: 5, name: "体育（1）", start: "15:55", end: "17:30", place: "地点等通知"),
    ]

    static func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        var c = DateComponents()
        c.year = y; c.month = m; c.day = d; c.hour = h; c.minute = min
        return Calendar.current.date(from: c) ?? Date()
    }

    static let todos: [TodoItem] = [
        .init(title: "晚会彩排集合", detail: "体育馆三楼，带正装和工牌；高数17:30下课直接去",
              due: date(2026, 12, 21, 17, 45)),
        .init(title: "晚会二次彩排集合", detail: "体育馆三楼，迟到扣志愿时长；学院批假一整天",
              due: date(2026, 12, 22, 9, 0)),
        .init(title: "期末考试 · 高等数学（1）", detail: "博行楼 A5 S101，座号39",
              due: date(2027, 1, 11, 9, 0)),
        .init(title: "期末考试 · 大学英语（1）", detail: "博行楼 A5 N103，座号38",
              due: date(2027, 1, 11, 14, 0)),
        .init(title: "期末考试 · 计算机程序设计", detail: "博雅楼 A1 N202，座号39",
              due: date(2027, 1, 12, 9, 0)),
        .init(title: "期末考试 · 思想道德与法治（机考）", detail: "博文楼 A2 S402，座号81",
              due: date(2027, 1, 12, 14, 30)),
        .init(title: "期末考试 · 线性代数", detail: "博文楼 A2 S205，座号39",
              due: date(2027, 1, 13, 9, 0)),
    ]
}
