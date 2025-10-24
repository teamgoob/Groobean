//
//  ㅋ.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//
//
import SwiftUI

// MARK: - 커스텀 네비게이션, WebView
struct WebViewScreen: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    @State private var canGoBack = false
    let url: URL
    let title: String

    private var webView: WebView

    init(url: URL, title: String) {
        self.url = url
        self.title = title
        self.webView = WebView(url: url, canGoBack: .constant(false))
    }
    
    var body: some View {
            webView
                .background(EnableSwipeBack())
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbarBackground(Color.white, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            if !webView.goBackIfNeeded() {
                                dismiss()
                                hideFloatingTabBar.wrappedValue = false
                            }
                        }) {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
                .onAppear {
                    hideFloatingTabBar.wrappedValue = true
                }
                .onDisappear {
                    hideFloatingTabBar.wrappedValue = false
                }
                
        }

}
