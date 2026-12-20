import SwiftUI

/// 课表：可增删改，本地持久化；预填 2026-12-21 至 12-27 真实课表
struct ScheduleView: View {
    @EnvironmentObject private var store: AppStore
    @State private var weekday = AppStore.todayWeekday
    @State private var editing: Course? = nil
    @State private var adding = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("课表").font(.largeTitle.bold()).foregroundStyle(Theme.ink)
                        Spacer()
                        Button { adding = true } label: {
                            Label("添加", systemImage: "plus")
                        }
                        .buttonStyle(.glass)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(1...7, id: \.self) { day in
                                Chip(title: Fmt.weekdayNames[day - 1] +
                                     (day == AppStore.todayWeekday ? " · 今天" : ""),
                                     selected: weekday == day) { weekday = day }
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    let dayCourses = store.courses(on: weekday)
                    if dayCourses.isEmpty {
                        Card {
                            VStack(spacing: 8) {
                                Image(systemName: "cup.and.saucer.fill")
                                    .font(.title).foregroundStyle(Theme.accent)
                                Text("\(Fmt.weekdayNames[weekday - 1])没有课")
                                    .font(.headline).foregroundStyle(Theme.ink)
                                Text("点右上角「添加」可以自己加课，改动会保存在本机。")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                    } else {
                        ForEach(dayCourses) { course in
                            Card {
                                HStack(spacing: 14) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(course.start).font(.headline)
                                        Text(course.end).font(.caption).foregroundStyle(.secondary)
                                    }
                                    .frame(width: 56, alignment: .leading)
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Theme.accent).frame(width: 4, height: 48)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(course.name).font(.headline).foregroundStyle(Theme.ink)
                                        Label(course.place, systemImage: "mappin.and.ellipse")
                                            .font(.caption).foregroundStyle(.secondary)
                                        if !course.note.isEmpty {
                                            Text(course.note)
                                                .font(.caption.weight(.medium))
                                                .foregroundStyle(.orange)
                                        }
                                    }
                                    Spacer()
                                    Button { editing = course } label: {
                                        Image(systemName: "pencil.circle.fill")
                                            .font(.title3).foregroundStyle(Theme.accent)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    fixedCard
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationBarHidden(true)
            .sheet(isPresented: $adding) {
                CourseEditor(course: Course(weekday: weekday, name: "", start: "08:30",
                                            end: "10:05", place: ""),
                             onSave: { new in store.courses.append(new) })
            }
            .sheet(item: $editing) { course in
                CourseEditor(course: course, onSave: { updated in
                    if let i = store.courses.firstIndex(where: { $0.id == updated.id }) {
                        store.courses[i] = updated
                    }
                }, onDelete: {
                    store.courses.removeAll { $0.id == course.id }
                })
            }
        }
    }

    private var fixedCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "固定安排")
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Label("早读：周一至周五 07:40 · A5 N203（07:10 出发）", systemImage: "sunrise.fill")
                    Divider()
                    Label("晚自习：周日至周四 19:00 · 周一/三 A6 N301，周日/二/四 A5 N203",
                          systemImage: "moon.fill")
                    Divider()
                    Label("12月22日（周二）学院批假一整天，09:00 体育馆三楼彩排集合",
                          systemImage: "exclamationmark.circle.fill")
                        .foregroundStyle(.orange)
                }
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
            }
            Text("课表保存在本机，可自由增删改；学校正式课表以教务系统为准。")
                .font(.footnote).foregroundStyle(.secondary)
        }
    }
}

struct CourseEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var course: Course
    var onSave: (Course) -> Void
    var onDelete: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section("课程") {
                    TextField("课程名", text: $course.name)
                    Picker("星期", selection: $course.weekday) {
                        ForEach(1...7, id: \.self) { day in
                            Text(Fmt.weekdayNames[day - 1]).tag(day)
                        }
                    }
                    TextField("开始时间，如 10:25", text: $course.start)
                        .keyboardType(.numbersAndPunctuation)
                    TextField("结束时间，如 12:00", text: $course.end)
                        .keyboardType(.numbersAndPunctuation)
                    TextField("教室，如 博思楼 A6 S404", text: $course.place)
                    TextField("备注（可选）", text: $course.note)
                }
                if let onDelete {
                    Section {
                        Button("删除这门课", role: .destructive) {
                            onDelete()
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(course.name.isEmpty ? "添加课程" : "编辑课程")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(course)
                        dismiss()
                    }
                    .disabled(course.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
