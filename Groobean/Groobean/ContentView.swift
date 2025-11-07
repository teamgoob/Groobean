//
//  ContentView.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI

// MARK: - ContentView
struct ContentView: View {
    @StateObject private var manager = DeleteAccountManager.shared
    // 네트워크 연결 상태를 관찰하기 위한 모니터
    private var networkMonitor = NetworkMonitor.shared
    
    var body: some View {
        ZStack {
            if networkMonitor.isConnected {
                // 현재 로그인 상태에 따라 다른 화면 표시
                switch AuthManager.shared.isLoggedIn {
                case nil:
                    // 로그인 상태 확인 중에 표시
                    LoginCheckingView()
                case true:
                    if let currentUserData = AuthManager.shared.currentUserData {
                        switch currentUserData.groupIds.isEmpty {
                        case true:
                            // 사용자가 속한 그룹이 없는 경우
                            NoGroupView()
                        case false:
                            // 사용자가 속한 그룹이 있는 경우
                            MainTabView()
                        }
                    }
                    else {
                        // 사용자 정보를 불러오지 못한 경우 다시 로그인
                        LoginSelectingView()
                    }
                case false:
                    // 로그인 / 회원가입 선택 화면
                    LoginSelectingView()
                case .some(_):
                    // 디폴트
                    LoginCheckingView()
                }
            } else {
                NetworkErrorView()
            }
        }
        .fullScreenCover(isPresented: $manager.showSheet) { DeleteAccountNoticeView()
        }
        
    }
}

#Preview {
    ContentView()
}
