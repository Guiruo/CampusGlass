import SwiftUI

struct ServicesView: View {
    @State private var query = ""
    @State private var category = Catalog.categories[0]

    private var filtered: [ServiceItem] {
        if query.isEmpty {
            return Catalog.services.filter { $0.category == category }
        }
        return Catalog.services.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.category.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("服务").font(.largeTitle.bold()).foregroundStyle(Theme.ink)

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField("搜索服务", text: $query)
                            .textInputAutocapitalization(.never)
                        if !query.isEmpty {
                            Button { query = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .glassEffect(.regular, in: Capsule())

                    if query.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(Catalog.categories, id: \.self) { c in
                                    Chip(title: c, selected: category == c) { category = c }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }

                    if filtered.isEmpty {
                        ContentUnavailableView("没有找到「\(query)」",
                                               systemImage: "magnifyingglass",
                                               description: Text("换个关键词试试"))
                            .padding(.top, 40)
                    } else {
                        Card(padding: 8) {
                            VStack(spacing: 0) {
                                ForEach(filtered) { item in
                                    NavigationLink {
                                        DestinationView(item: item)
                                    } label: {
                                        HStack(spacing: 14) {
                                            IconBadge(icon: item.icon, size: 44)
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(item.name)
                                                    .font(.body.weight(.medium))
                                                    .foregroundStyle(Theme.ink)
                                                if !item.note.isEmpty {
                                                    Text(item.note)
                                                        .font(.caption).foregroundStyle(.secondary)
                                                } else if !query.isEmpty {
                                                    Text(item.category)
                                                        .font(.caption).foregroundStyle(.secondary)
                                                }
                                            }
                                            Spacer()
                                            SourceTag(isLocal: item.isLocal)
                                            Image(systemName: "chevron.right")
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(.tertiary)
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 10)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    if item.id != filtered.last?.id {
                                        Divider().padding(.leading, 68)
                                    }
                                }
                            }
                        }
                    }

                    Text("「本地功能」数据只存在这台手机上；「官方网页」打开学校官方站点，登录由你本人在官方页面完成。本应用是非官方原型，不直连学校账号数据。")
                        .font(.footnote).foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationBarHidden(true)
        }
    }
}
