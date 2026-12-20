import SwiftUI

/// 资讯：联网抓取学校官网公开新闻列表，失败回退内置示例
struct NewsView: View {
    @State private var category: NewsCategory = .headlines
    @State private var items: [NewsItem] = []
    @State private var loading = false
    @State private var offline = false
    @State private var query = ""

    private var shown: [NewsItem] {
        query.isEmpty ? items : items.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("资讯").font(.largeTitle.bold()).foregroundStyle(Theme.ink)
                        Spacer()
                        if loading { ProgressView() }
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField("搜索资讯标题", text: $query)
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

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(NewsCategory.allCases) { c in
                                Chip(title: c.rawValue, selected: category == c) {
                                    category = c
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    if offline {
                        Label("联网抓取失败，正在显示内置示例（离线）", systemImage: "wifi.slash")
                            .font(.footnote).foregroundStyle(.orange)
                    } else if !items.isEmpty {
                        Label("来源：学校官网 aiit.edu.cn 公开列表", systemImage: "checkmark.circle")
                            .font(.footnote).foregroundStyle(.secondary)
                    }

                    if shown.isEmpty && !loading {
                        ContentUnavailableView("暂无资讯", systemImage: "newspaper",
                                               description: Text("下拉或切换分类重试"))
                            .padding(.top, 30)
                    }

                    ForEach(shown) { item in
                        NavigationLink {
                            WebPageView(title: item.category, urlString: item.url)
                        } label: {
                            Card {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(item.title)
                                        .font(.headline).foregroundStyle(Theme.ink)
                                        .multilineTextAlignment(.leading)
                                    HStack(spacing: 8) {
                                        Text(item.source)
                                        if !item.dateText.isEmpty { Text(item.dateText) }
                                        Spacer()
                                        Text("阅读原文")
                                        Image(systemName: "arrow.up.right")
                                    }
                                    .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    Link(destination: URL(string: "https://www.aiit.edu.cn")!) {
                        Label("打开学校官网", systemImage: "safari.fill")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.glassProminent)
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .pageBackground()
            .navigationBarHidden(true)
            .refreshable { await load() }
            .task(id: category) { await load() }
        }
    }

    private func load() async {
        loading = true
        defer { loading = false }
        let urlString = "https://www.aiit.edu.cn/node/\(category.nodeID)"
        guard let url = URL(string: urlString) else { fallback(); return }
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 26_0 like Mac OS X)",
                         forHTTPHeaderField: "User-Agent")
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let html = String(decoding: data, as: UTF8.self)
            let parsed = Self.parse(html: html, category: category.rawValue)
            if parsed.isEmpty {
                fallback()
            } else {
                items = parsed
                offline = false
            }
        } catch {
            fallback()
        }
    }

    private func fallback() {
        items = Catalog.sampleNews.filter { $0.category == category.rawValue }
        if items.isEmpty { items = Catalog.sampleNews }
        offline = true
    }

    /// 解析官网列表页：文章链接形如 https://www.aiit.edu.cn:443/info/191359
    static func parse(html: String, category: String) -> [NewsItem] {
        let pattern = #"<a[^>]+href="(https://www\.aiit\.edu\.cn(?::443)?/info/\d+)"[^>]*>(.*?)</a>"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else {
            return []
        }
        let ns = html as NSString
        var seen = Set<String>()
        var result: [NewsItem] = []
        for match in regex.matches(in: html, range: NSRange(location: 0, length: ns.length)) {
            let link = ns.substring(with: match.range(at: 1))
            var title = ns.substring(with: match.range(at: 2))
            title = title.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            title = title
                .replacingOccurrences(of: "&nbsp;", with: " ")
                .replacingOccurrences(of: "&amp;", with: "&")
                .replacingOccurrences(of: "&quot;", with: "\"")
                .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard title.count >= 8, !title.contains("宣传片"), !seen.contains(link) else { continue }
            seen.insert(link)
            result.append(NewsItem(title: title, source: "学校官网", dateText: "",
                                   url: link, category: category))
            if result.count >= 20 { break }
        }
        return result
    }
}
