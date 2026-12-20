import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore
    @State private var editingProfile = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    accountCard
                    statsCard
                    settingsCard
                    aboutCard
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationBarHidden(true)
            .sheet(isPresented: $editingProfile) {
                ProfileEditor(profile: store.profile) { store.profile = $0 }
            }
        }
    }

    private var header: some View {
        GlassCard {
            HStack(spacing: 16) {
                Text(String(store.profile.name.prefix(1)))
                    .font(.title.bold()).foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(Theme.accent, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.profile.name).font(.title2.bold()).foregroundStyle(Theme.ink)
                    Text("\(store.profile.className) · \(store.profile.role)")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(store.profile.school)
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button { editingProfile = true } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title2).foregroundStyle(Theme.accent)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
    }

    private var accountCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "学校账号")
            Card {
                VStack(alignment: .leading, spacing: 14) {
                    NavigationLink {
                        WebPageView(title: "学校账号登录", urlString: "https://in.aiit.edu.cn/")
                    } label: {
                        accountRow(icon: "person.crop.circle.fill",
                                   title: "学校账号登录（信息门户）",
                                   detail: "统一身份认证，登录后可用官方服务")
                    }
                    .buttonStyle(.plain)
                    Divider()
                    NavigationLink {
                        WebPageView(title: "服务大厅", urlString: "https://in.aiit.edu.cn/app-portal/")
                    } label: {
                        accountRow(icon: "square.grid.2x2.fill",
                                   title: "安小信服务大厅",
                                   detail: "课表、成绩、一卡通等官方服务")
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("账号密码在官方页面输入，App 不收集保存；登录状态由官方网页 cookie 保持。")
                .font(.footnote).foregroundStyle(.secondary)
        }
    }

    private func accountRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            IconBadge(icon: icon)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(Theme.ink)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            SourceTag(isLocal: false)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }

    private var statsCard: some View {
        Card {
            HStack(spacing: 0) {
                statItem("跑步", String(format: "%.1f km", store.totalRunKm))
                Divider().frame(height: 36)
                statItem("素质学分", String(format: "%.1f", store.totalCredits))
                Divider().frame(height: 36)
                statItem("绩点", String(format: "%.2f", store.gpa))
                Divider().frame(height: 36)
                statItem("一卡通", String(format: "¥%.0f", store.cardBalance))
            }
        }
    }

    private func statItem(_ label: String, _ value: String) -> some View {
        VStack(spacing: 3) {
            Text(value).font(.headline).foregroundStyle(Theme.ink)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "设置")
            Card {
                VStack(alignment: .leading, spacing: 14) {
                    Toggle(isOn: Binding(
                        get: { store.settings.morningReminder },
                        set: { store.settings.morningReminder = $0; store.refreshReminders() }
                    )) {
                        Label("早读提醒（周一至周五 07:00）", systemImage: "sunrise.fill")
                            .font(.subheadline)
                    }
                    Divider()
                    Toggle(isOn: Binding(
                        get: { store.settings.eveningReminder },
                        set: { store.settings.eveningReminder = $0; store.refreshReminders() }
                    )) {
                        Label("晚自习提醒（周日至周四 18:30）", systemImage: "moon.fill")
                            .font(.subheadline)
                    }
                    Divider()
                    Stepper("学期跑步目标 \(Int(store.settings.runGoalKm)) 公里",
                            value: Binding(
                                get: { store.settings.runGoalKm },
                                set: { store.settings.runGoalKm = $0 }
                            ), in: 10...300, step: 10)
                        .font(.subheadline)
                }
            }
            Text("提醒走 iOS 本地通知，首次开启会申请通知权限；关掉开关即取消已调度的提醒。")
                .font(.footnote).foregroundStyle(.secondary)
        }
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "关于")
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    row("应用", "安小信·玻璃版 1.0")
                    Divider()
                    row("开发者", "归若")
                    Divider()
                    Text("非官方原型：这是归若自制的液态玻璃校园客户端，与学校及官方「安小信」无关。课表、待办、跑步、成绩、学分、一卡通均为本地记录；资讯来自学校官网公开列表；需要登录的官方服务通过内置浏览器打开官方网页，由本人登录。官方账号数据（官方成绩、考勤打卡、智慧运动上传）没有公开接口，无法在第三方客户端内直连。")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline.weight(.medium)).foregroundStyle(Theme.ink)
        }
    }
}

struct ProfileEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var profile: Profile
    var onSave: (Profile) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("姓名", text: $profile.name)
                TextField("班级", text: $profile.className)
                TextField("身份", text: $profile.role)
                TextField("学校", text: $profile.school)
            }
            .navigationTitle("编辑个人信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { onSave(profile); dismiss() }
                        .disabled(profile.name.isEmpty)
                }
            }
        }
    }
}
