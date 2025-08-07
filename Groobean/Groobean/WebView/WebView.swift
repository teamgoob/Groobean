//
//  WebView.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI
import WebKit

// MARK: - 웹뷰(UIKit -> SwiftUI 변환)
// MARK: [Note] - 해당 구조체는 단순히 변환만한 구조체로 사용시 WebViewScreeenView 안에서 사용해주세요
struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var canGoBack: Bool
    
    #if !TARGET_INTERFACE_BUILDER
    let webView = WKWebView()
    #endif

    func makeUIView(context: Context) -> WKWebView {
#if !TARGET_INTERFACE_BUILDER
        print("WKWebView might crash in SwiftUI Preview")
        #endif
        
        webView.navigationDelegate = context.coordinator
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView

        init(_ parent: WebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.canGoBack = webView.canGoBack
        }
    }

    func goBackIfNeeded() -> Bool {
        if webView.canGoBack {
            webView.goBack()
            return true
        }
        return false
    }
}
