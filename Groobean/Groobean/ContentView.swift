//
//  ContentView.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI

// MARK: - ContentView
struct ContentView: View {
    var body: some View {
        // 현재 로그인 상태에 따라 다른 화면 표시
        switch AuthManager.shared.isLoggedIn {
        case nil:
            // 로그인 상태 확인 중에 표시
            LoginCheckingView()
        case true:
            // 로그인 성공 시 그룹 대시보드로 이동
            MainTabView()
        case false:
            // 로그인 / 회원가입 선택 화면
            LoginSelectingView()
        case .some(_):
            // 디폴트
            LoginCheckingView()
        }
    }
}

#Preview {
    ContentView()
}
