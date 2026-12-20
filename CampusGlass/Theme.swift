import SwiftUI
import WebKit
import Combine

// MARK: - 配色：浅色清爽，系统蓝点缀，无暗黑/暗紫/光晕

enum Theme {
    static let accent = Color(red: 0.0, green: 0.48, blue: 1.0)
    static let ink = Color(red: 0.10, green: 0.16, blue: 0.28)
    static let page = Color(red: 0.95, green: 0.97, blue: 1.0)
    static let card = Color.white
}

extension View {
    func pageBackground() -> some View {
        background(Theme.page.ignoresSafeArea())
    }
}

/// 白色圆角卡片
struct Card<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 10, y: 3)
    }
}

/// 液态玻璃卡片（原生 glassEffect）
struct GlassCard<Content: View>: View {
    var padding: CGFloat = 18
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

struct SectionTitle: View {
    var title: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.title3.bold()).foregroundStyle(Theme.ink)
            Spacer()
            if let trailing {
                Text(trailing).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}

/// SF Symbol 图标徽章（浅色圆底）
struct IconBadge: View {
    var icon: String
    var tint: Color = Theme.accent
    var size: CGFloat = 46
    var body: some View {
        Image(systemName: icon)
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: size * 0.32, style: .continuous))
    }
}

/// 分类胶囊
struct Chip: View {
    var title: String
    var selected: Bool
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(selected ? .semibold : .regular))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
        }
        .buttonStyle(.glass)
        .tint(selected ? Theme.accent : .secondary)
    }
}

/// 来源标注：本地功能 / 官方网页
struct SourceTag: View {
    var isLocal: Bool
    var body: some View {
        Text(isLocal ? "本地功能" : "官方网页")
            .font(.caption2.weight(.medium))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background((isLocal ? Color.green : Color.orange).opacity(0.14), in: Capsule())
            .foregroundStyle(isLocal ? Color.green : Color.orange)
    }
}

// MARK: - 内置浏览器（打开官方公开网页，登录由用户本人在官方页面完成）

final class WebViewStore: NSObject, ObservableObject, WKNavigationDelegate {
    // 使用默认持久化 websiteDataStore，官方网页 cookie 得以保留登录状态；
    // 切勿改为 nonPersistent，否则每次打开都要重新登录。
    let webView: WKWebView = {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        return WKWebView(frame: .zero, configuration: config)
    }()
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var loadFailed = false
    private var cancellables: Set<AnyCancellable> = []

    override init() {
        super.init()
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.publisher(for: \.canGoBack).assign(to: &$canGoBack)
        webView.publisher(for: \.canGoForward).assign(to: &$canGoForward)
        webView.publisher(for: \.isLoading).assign(to: &$isLoading)
    }

    func load(_ url: URL) {
        if webView.url == nil {
            webView.load(URLRequest(url: url))
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        loadFailed = true
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        loadFailed = true
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadFailed = false
    }
}

struct WebPageView: View {
    var title: String
    var urlString: String
    @StateObject private var store = WebViewStore()

    var body: some View {
        VStack(spacing: 0) {
            if store.loadFailed {
                Label("页面加载失败。教务系统等站点可能限制校园网或拦截请求，可改从「信息门户」进入，或点右上角在 Safari 打开。",
                      systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote).foregroundStyle(.orange)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.12))
            }
            if let url = URL(string: urlString) {
                WebView(webView: store.webView)
                    .ignoresSafeArea(edges: .bottom)
                    .onAppear { store.load(url) }
                    .overlay(alignment: .top) {
                        if store.isLoading { ProgressView().padding(8) }
                    }
                    .toolbar {
                        ToolbarItemGroup(placement: .topBarTrailing) {
                            Button { store.webView.goBack() } label: {
                                Image(systemName: "chevron.left")
                            }
                            .disabled(!store.canGoBack)
                            Button { store.webView.goForward() } label: {
                                Image(systemName: "chevron.right")
                            }
                            .disabled(!store.canGoForward)
                            Button { store.webView.reload() } label: {
                                Image(systemName: "arrow.clockwise")
                            }
                            Link(destination: url) {
                                Image(systemName: "safari")
                            }
                        }
                    }
            } else {
                ContentUnavailableView("链接无效", systemImage: "link.badge.plus")
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WebView: UIViewRepresentable {
    var webView: WKWebView
    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// MARK: - 格式化小工具

enum Fmt {
    static func countdown(to date: Date) -> String {
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: Date()),
                                      to: cal.startOfDay(for: date)).day ?? 0
        if days > 0 { return "还有 \(days) 天" }
        if days == 0 { return "就是今天" }
        return "已结束"
    }

    static func dateTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 HH:mm"
        return f.string(from: date)
    }

    static func duration(_ seconds: Int) -> String {
        let h = seconds / 3600, m = (seconds % 3600) / 60, s = seconds % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }

    static func pace(distanceMeters: Double, seconds: Int) -> String {
        guard distanceMeters > 50 else { return "--'--\"" }
        let perKm = Double(seconds) / (distanceMeters / 1000)
        return String(format: "%d'%02d\"", Int(perKm) / 60, Int(perKm) % 60)
    }

    static let weekdayNames = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
}
