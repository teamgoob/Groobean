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
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            if !webView.goBackIfNeeded() {
                                dismiss()
                            }
                        }) {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
        }
//    var body: some View {
//        VStack(spacing: 0) {
//            HStack {
//                Button(action: {
//                    if !webView.goBackIfNeeded() {
//                        dismiss()
//                    }
//                }) {
//                    Image(systemName: "chevron.left")
//                        .font(.title3)
//                        .foregroundStyle(.black)
//                        .padding()
//                }
//                Spacer()
//                Text(title)
//                    .font(.headline)
//                    .padding()
//                Spacer()
//            }
//
//            webView
//                .edgesIgnoringSafeArea(.bottom)
//        }
//        .navigationBarHidden(true)
//        
//    }
}
