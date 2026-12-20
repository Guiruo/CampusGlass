import SwiftUI
import CoreLocation

// MARK: - 待办与考试（可增删勾选，本地持久化）

struct TodosView: View {
    @EnvironmentObject private var store: AppStore
    @State private var adding = false
    @State private var editing: TodoItem? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("待办与考试").font(.title.bold()).foregroundStyle(Theme.ink)
                    Spacer()
                    Button { adding = true } label: { Label("添加", systemImage: "plus") }
                        .buttonStyle(.glass)
                }
                if store.todos.isEmpty {
                    ContentUnavailableView("暂无待办", systemImage: "checklist",
                                           description: Text("点右上角添加"))
                }
                ForEach(store.todos.sorted {
                    ($0.due ?? .distantFuture) < ($1.due ?? .distantFuture)
                }) { todo in
                    Card {
                        HStack(spacing: 12) {
                            Button { toggle(todo) } label: {
                                Image(systemName: todo.done ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(todo.done ? Color.green : Color.secondary)
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(todo.title)
                                    .font(.headline)
                                    .foregroundStyle(todo.done ? .secondary : Theme.ink)
                                    .strikethrough(todo.done)
                                if !todo.detail.isEmpty {
                                    Text(todo.detail).font(.caption).foregroundStyle(.secondary)
                                }
                                if let due = todo.due {
                                    Text("\(Fmt.dateTime(due)) · \(Fmt.countdown(to: due))")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Theme.accent)
                                }
                            }
                            Spacer()
                            Button { editing = todo } label: {
                                Image(systemName: "pencil.circle.fill")
                                    .font(.title3).foregroundStyle(Theme.accent)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Text("期末考试与彩排事项已预填，倒计时按今天实时计算；全部保存在本机。")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(20)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $adding) {
            TodoEditor(todo: TodoItem(title: "", due: Date()), onSave: { store.todos.append($0) })
        }
        .sheet(item: $editing) { todo in
            TodoEditor(todo: todo, onSave: { updated in
                if let i = store.todos.firstIndex(where: { $0.id == updated.id }) {
                    store.todos[i] = updated
                }
            }, onDelete: {
                store.todos.removeAll { $0.id == todo.id }
            })
        }
    }

    private func toggle(_ todo: TodoItem) {
        if let i = store.todos.firstIndex(where: { $0.id == todo.id }) {
            store.todos[i].done.toggle()
        }
    }
}

struct TodoEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var todo: TodoItem
    @State private var hasDue: Bool
    @State private var dueDate: Date
    var onSave: (TodoItem) -> Void
    var onDelete: (() -> Void)? = nil

    init(todo: TodoItem, onSave: @escaping (TodoItem) -> Void, onDelete: (() -> Void)? = nil) {
        _todo = State(initialValue: todo)
        _hasDue = State(initialValue: todo.due != nil)
        _dueDate = State(initialValue: todo.due ?? Date())
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("事项") {
                    TextField("标题", text: $todo.title)
                    TextField("详情（地点、座号等）", text: $todo.detail)
                    Toggle("有截止时间", isOn: $hasDue)
                    if hasDue {
                        DatePicker("时间", selection: $dueDate,
                                   displayedComponents: [.date, .hourAndMinute])
                    }
                }
                if let onDelete {
                    Section {
                        Button("删除", role: .destructive) { onDelete(); dismiss() }
                    }
                }
            }
            .navigationTitle(todo.title.isEmpty ? "添加待办" : "编辑待办")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        todo.due = hasDue ? dueDate : nil
                        onSave(todo)
                        dismiss()
                    }
                    .disabled(todo.title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - 智慧运动（本地 GPS 跑步记录，非官方成绩上传）

final class RunTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var distanceMeters: Double = 0
    @Published var seconds: Int = 0
    @Published var isRunning = false
    @Published var authorized = false

    private let manager = CLLocationManager()
    private var lastLocation: CLLocation?
    private var timer: Timer?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 3
        manager.activityType = .fitness
    }

    func start() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
        isRunning = true
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, self.isRunning else { return }
            self.seconds += 1
        }
    }

    func pause() {
        isRunning = false
        manager.stopUpdatingLocation()
        lastLocation = nil
    }

    func reset() {
        pause()
        timer?.invalidate()
        distanceMeters = 0
        seconds = 0
        lastLocation = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorized = manager.authorizationStatus == .authorizedWhenInUse ||
                     manager.authorizationStatus == .authorizedAlways
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isRunning else { return }
        for location in locations {
            guard location.horizontalAccuracy > 0, location.horizontalAccuracy < 30 else { continue }
            if let last = lastLocation {
                let delta = location.distance(from: last)
                if delta >= 2, delta < 100 {
                    distanceMeters += delta
                }
            }
            lastLocation = location
        }
    }
}

struct RunView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var tracker = RunTracker()
    @State private var showSaved = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("智慧运动").font(.title.bold()).foregroundStyle(Theme.ink)

                GlassCard {
                    VStack(spacing: 14) {
                        Text(String(format: "%.2f", tracker.distanceMeters / 1000))
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.ink)
                        Text("公里").font(.subheadline).foregroundStyle(.secondary)
                        HStack(spacing: 28) {
                            stat("时长", Fmt.duration(tracker.seconds))
                            stat("配速", Fmt.pace(distanceMeters: tracker.distanceMeters,
                                                  seconds: tracker.seconds))
                        }
                        HStack(spacing: 14) {
                            if tracker.isRunning {
                                Button { tracker.pause() } label: {
                                    Label("暂停", systemImage: "pause.fill")
                                        .frame(maxWidth: .infinity).padding(.vertical, 6)
                                }
                                .buttonStyle(.glass)
                            } else {
                                Button { tracker.start() } label: {
                                    Label(tracker.seconds == 0 ? "开始跑步" : "继续",
                                          systemImage: "play.fill")
                                        .frame(maxWidth: .infinity).padding(.vertical, 6)
                                }
                                .buttonStyle(.glassProminent)
                            }
                            Button { finish() } label: {
                                Label("结束保存", systemImage: "flag.fill")
                                    .frame(maxWidth: .infinity).padding(.vertical, 6)
                            }
                            .buttonStyle(.glass)
                            .disabled(tracker.seconds == 0)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                goalCard
                historyCard

                Text("本地 GPS 记录，仅保存在这台手机上，不会上传到学校智慧运动系统，也不能替代官方跑步打卡。")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(20)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationBarTitleDisplayMode(.inline)
        .alert("已保存到本地记录", isPresented: $showSaved) {
            Button("好", role: .cancel) {}
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.title3.bold()).foregroundStyle(Theme.ink)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var goalCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("学期目标").font(.headline).foregroundStyle(Theme.ink)
                    Spacer()
                    Text(String(format: "%.1f / %.0f km", store.totalRunKm, store.settings.runGoalKm))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                ProgressView(value: min(store.totalRunKm, store.settings.runGoalKm),
                             total: max(store.settings.runGoalKm, 1))
                    .tint(Theme.accent)
                Stepper("目标 \(Int(store.settings.runGoalKm)) 公里", value: Binding(
                    get: { store.settings.runGoalKm },
                    set: { store.settings.runGoalKm = $0 }
                ), in: 10...300, step: 10)
                .font(.subheadline)
            }
        }
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "历史记录", trailing: "\(store.runs.count) 次")
            if store.runs.isEmpty {
                Card { Text("还没有记录，跑完第一次点「结束保存」就会出现在这里。")
                    .font(.subheadline).foregroundStyle(.secondary) }
            } else {
                ForEach(store.runs.sorted { $0.date > $1.date }) { run in
                    Card {
                        HStack(spacing: 12) {
                            IconBadge(icon: "figure.run", size: 44)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(String(format: "%.2f 公里", run.distanceMeters / 1000))
                                    .font(.headline).foregroundStyle(Theme.ink)
                                Text(Fmt.dateTime(run.date))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(Fmt.duration(run.durationSeconds)).font(.subheadline)
                                Text("配速 " + Fmt.pace(distanceMeters: run.distanceMeters,
                                                        seconds: run.durationSeconds))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Button(role: .destructive) {
                                store.runs.removeAll { $0.id == run.id }
                            } label: {
                                Image(systemName: "trash").foregroundStyle(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func finish() {
        let record = RunRecord(date: Date(), distanceMeters: tracker.distanceMeters,
                               durationSeconds: tracker.seconds)
        store.runs.append(record)
        tracker.reset()
        showSaved = true
    }
}

// MARK: - 考试成绩（本地账本，自动算绩点）

struct GradesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var adding = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("考试成绩").font(.title.bold()).foregroundStyle(Theme.ink)
                    Spacer()
                    Button { adding = true } label: { Label("录入", systemImage: "plus") }
                        .buttonStyle(.glass)
                }
                GlassCard {
                    HStack(spacing: 28) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(format: "%.2f", store.gpa))
                                .font(.largeTitle.bold()).foregroundStyle(Theme.ink)
                            Text("绩点 GPA（本地估算）").font(.caption).foregroundStyle(.secondary)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(format: "%.1f", store.averageScore))
                                .font(.largeTitle.bold()).foregroundStyle(Theme.ink)
                            Text("平均分").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                }
                if store.grades.isEmpty {
                    Card { Text("还没有成绩。考完一门就录一门，绩点自动算。")
                        .font(.subheadline).foregroundStyle(.secondary) }
                }
                ForEach(store.grades) { grade in
                    Card {
                        HStack(spacing: 12) {
                            IconBadge(icon: "a.square.fill", size: 44)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(grade.course).font(.headline).foregroundStyle(Theme.ink)
                                Text("学分 \(grade.credit, specifier: "%.1f") · 绩点 \(AppStore.point(for: grade.score), specifier: "%.1f")")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(grade.score, specifier: "%.0f")")
                                .font(.title3.bold())
                                .foregroundStyle(grade.score >= 60 ? Theme.accent : Color.red)
                            Button(role: .destructive) {
                                store.grades.removeAll { $0.id == grade.id }
                            } label: { Image(systemName: "trash").foregroundStyle(.red) }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Text("本地记录，非官方数据同步；官方成绩以教务系统为准。")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(20)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $adding) { GradeEditor { store.grades.append($0) } }
    }
}

struct GradeEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var course = ""
    @State private var score = ""
    @State private var credit = "3"
    var onSave: (GradeRecord) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("课程名", text: $course)
                TextField("分数（0–100）", text: $score).keyboardType(.decimalPad)
                TextField("学分", text: $credit).keyboardType(.decimalPad)
            }
            .navigationTitle("录入成绩")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if let s = Double(score), let c = Double(credit) {
                            onSave(GradeRecord(course: course, score: s, credit: c))
                        }
                        dismiss()
                    }
                    .disabled(course.isEmpty || Double(score) == nil)
                }
            }
        }
    }
}

// MARK: - 素质学分（本地累计）

struct CreditsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var adding = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("素质学分").font(.title.bold()).foregroundStyle(Theme.ink)
                    Spacer()
                    Button { adding = true } label: { Label("录入", systemImage: "plus") }
                        .buttonStyle(.glass)
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(store.totalCredits, specifier: "%.1f")")
                            .font(.largeTitle.bold()).foregroundStyle(Theme.ink)
                        Text("已累计素质学分（本地记录）").font(.caption).foregroundStyle(.secondary)
                    }
                }
                if store.credits.isEmpty {
                    Card { Text("参加活动、社团、竞赛拿到学分后录进来，自动累计。")
                        .font(.subheadline).foregroundStyle(.secondary) }
                }
                ForEach(store.credits.sorted { $0.date > $1.date }) { credit in
                    Card {
                        HStack(spacing: 12) {
                            IconBadge(icon: "medal.fill", size: 44)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(credit.title).font(.headline).foregroundStyle(Theme.ink)
                                Text(Fmt.dateTime(credit.date))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("+\(credit.points, specifier: "%.1f")")
                                .font(.headline).foregroundStyle(Theme.accent)
                            Button(role: .destructive) {
                                store.credits.removeAll { $0.id == credit.id }
                            } label: { Image(systemName: "trash").foregroundStyle(.red) }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Text("本地记录，非官方数据同步；官方学分以学校系统为准。")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(20)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $adding) { CreditEditor { store.credits.append($0) } }
    }
}

struct CreditEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var points = ""
    var onSave: (CreditRecord) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("活动/项目名称", text: $title)
                TextField("学分，如 0.5", text: $points).keyboardType(.decimalPad)
            }
            .navigationTitle("录入学分")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if let p = Double(points) {
                            onSave(CreditRecord(title: title, points: p, date: Date()))
                        }
                        dismiss()
                    }
                    .disabled(title.isEmpty || Double(points) == nil)
                }
            }
        }
    }
}

// MARK: - 一卡通账本（本地记录余额与消费）

struct CardView: View {
    @EnvironmentObject private var store: AppStore
    @State private var adding = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("一卡通").font(.title.bold()).foregroundStyle(Theme.ink)
                    Spacer()
                    Button { adding = true } label: { Label("记一笔", systemImage: "plus") }
                        .buttonStyle(.glass)
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("¥\(store.cardBalance, specifier: "%.2f")")
                            .font(.largeTitle.bold()).foregroundStyle(Theme.ink)
                        Text("本地账本余额（手动记录）").font(.caption).foregroundStyle(.secondary)
                    }
                }
                if store.cardTxns.isEmpty {
                    Card { Text("先记一笔充值把余额对上，之后每次消费随手记。")
                        .font(.subheadline).foregroundStyle(.secondary) }
                }
                ForEach(store.cardTxns.sorted { $0.date > $1.date }) { txn in
                    Card {
                        HStack(spacing: 12) {
                            IconBadge(icon: txn.amount >= 0 ? "arrow.down.circle.fill" : "fork.knife",
                                      tint: txn.amount >= 0 ? .green : Theme.accent, size: 44)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(txn.title).font(.headline).foregroundStyle(Theme.ink)
                                Text(Fmt.dateTime(txn.date))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(txn.amount >= 0 ? "+" : "")¥\(txn.amount, specifier: "%.2f")")
                                .font(.headline)
                                .foregroundStyle(txn.amount >= 0 ? Color.green : Theme.ink)
                            Button(role: .destructive) {
                                store.cardTxns.removeAll { $0.id == txn.id }
                            } label: { Image(systemName: "trash").foregroundStyle(.red) }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Text("本地账本，非官方数据同步；真实余额以校园卡系统为准。")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(20)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $adding) { CardEditor { store.cardTxns.append($0) } }
    }
}

struct CardEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amount = ""
    @State private var isTopUp = false
    var onSave: (CardTxn) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Picker("类型", selection: $isTopUp) {
                    Text("消费").tag(false)
                    Text("充值").tag(true)
                }
                .pickerStyle(.segmented)
                TextField(isTopUp ? "备注，如 充值" : "备注，如 食堂午饭", text: $title)
                TextField("金额", text: $amount).keyboardType(.decimalPad)
            }
            .navigationTitle("记一笔")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if let a = Double(amount) {
                            onSave(CardTxn(title: title.isEmpty ? (isTopUp ? "充值" : "消费") : title,
                                           amount: isTopUp ? abs(a) : -abs(a), date: Date()))
                        }
                        dismiss()
                    }
                    .disabled(Double(amount) == nil)
                }
            }
        }
    }
}
