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
            GroupHomeView()
                .tabItem {
                    Image(systemName: "house")
                }
            // 공지 / 게시글 탭
            PostListView()
                .tabItem {
                    Image(systemName: "clipboard")
                }
            // 출석 탭
            Text("Attendance View")
                .tabItem {
                    Image(systemName: "checkmark.circle")
                }
            // 목표 탭
            Text("Goal View")
                .tabItem {
                    Image(systemName: "checkmark.circle")
                }
            // 일정 탭
            ScheduleListView()
                .tabItem {
                    Image(systemName: "calendar.badge.clock")
                }
//            // 프로필 / 설정 탭
//            ProfileSettingView()
//                .tabItem {
//                    Image(systemName: "person.crop.circle")
//                }
        }
    }
}

#Preview {
    MainTabView()
}
