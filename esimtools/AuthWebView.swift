//
//  AuthWebView.swift
//  esimtools
//
//  内嵌 WKWebView 完成 Giffgaff OAuth 登录,拦截 giffgaff:// 回调取出授权码
//

import SwiftUI
import WebKit

#if os(macOS)
struct AuthWebView: NSViewRepresentable {
    let url: URL
    let onCode: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onCode: onCode)
    }

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.customUserAgent =
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Safari/605.1.15"
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        let onCode: (String) -> Void
        private var finished = false

        init(onCode: @escaping (String) -> Void) {
            self.onCode = onCode
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url, url.scheme == "giffgaff" else {
                decisionHandler(.allow)
                return
            }
            decisionHandler(.cancel)

            guard !finished,
                  let code = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                      .queryItems?
                      .first(where: { $0.name == "code" })?
                      .value
            else { return }
            finished = true

            // 同步 WebView 的 Cookie 到共享存储,换取 token 时需要
            let onCode = onCode
            WKWebsiteDataStore.default().httpCookieStore.getAllCookies { cookies in
                cookies.forEach { HTTPCookieStorage.shared.setCookie($0) }
                onCode(code)
            }
        }

        // 页面里 target=_blank / window.open 的跳转直接在当前 WebView 加载,避免交给系统浏览器
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }
    }
}

struct AuthWebSheet: View {
    let url: URL
    let onCode: (String) -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Label("登录 Giffgaff", systemImage: "lock.shield")
                    .font(.headline)
                Spacer()
                Button("取消", action: onCancel)
            }
            .padding(12)
            .background(.ultraThinMaterial)

            AuthWebView(url: url, onCode: onCode)
        }
        .frame(width: 520, height: 680)
    }
}
#endif
