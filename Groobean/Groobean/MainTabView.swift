//
//  MainTabView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/29.
//

import SwiftUI

// MARK: 로그인 성공 시 표시할 메인 탭 화면
struct MainTabView: View {
    var body: some View {
        TabView {
            // 그룹 대시보드 탭
            Text("HomeView")
                .tabItem {
                    Image(systemName: "house")
                }
            // 공지 / 게시글 탭
            Text("Notification & Post List View")
                .tabItem {
                    Image(systemName: "clipboard")
                }
            // 출석 / 목표 탭
            Text("Attendance & Goal View")
                .tabItem {
                    Image(systemName: "checkmark.circle")
                }
            // 일정 탭
            Text("Schedule View")
                .tabItem {
                    Image(systemName: "calendar.badge.clock")
                }
            // 프로필 / 설정 탭
            Text("Profile & Setting View")
                .tabItem {
                    Image(systemName: "person.crop.circle")
                }
        }
    }
}

#Preview {
    MainTabView()
}
