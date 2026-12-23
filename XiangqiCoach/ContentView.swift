import SwiftUI
import WebKit

/// 独立离线容器：全部棋局规则、AI 与教学分析均内置于 App Bundle，
/// 运行时不依赖任何网络资源，并主动拦截所有 http/https 请求。
struct ContentView: View {
    var body: some View {
        OfflineChessView()
            .ignoresSafeArea()
            .background(Color(red: 0.898, green: 0.827, blue: 0.702))
    }
}

private struct OfflineChessView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsBackForwardNavigationGestures = false
        config.dataDetectorTypes = []

        // 硬性离线策略：屏蔽一切 http/https 请求（在加载本地文件前就绪）
        let rule = #"[{"trigger":{"url-filter":"^https?://"},"action":{"type":"block"}}]"#
        let done = DispatchSemaphore(value: 0)
        var blockList: WKContentRuleList?
        WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "xiangqi-offline-only",
            encodedContentRuleList: rule
        ) { list, _ in
            blockList = list
            done.signal()
        }
        _ = done.wait(timeout: .now() + 1.0)
        if let blockList { config.userContentController.add(blockList) }

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.898, green: 0.827, blue: 0.702, alpha: 1)
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.decelerationRate = .normal

        if let url = Bundle.main.url(forResource: "xiangqi", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: Bundle.main.bundleURL)
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
