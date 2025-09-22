//
//  MainTabView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/29.
//

import SwiftUI

// MARK: 로그인 성공 시 표시할 메인 탭 화면
struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var hideFloatingTabBar = false

    var body: some View {
        ZStack {
            // 현재 선택된 탭의 뷰 표시
            Group {
                switch selectedTab {
                case 0:
                    GroupSelectingMenuView {
                        AttendanceView()  // 출석
                    }
                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                case 1:
                    BoardListView()   // 게시판
                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                case 2:
                    GroupSelectingMenuView {
                        GoalView()        // 목표
                            .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                    }
                case 3:
                    ScheduleListView() // 일정
                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                case 4:
                    ProfileSettingView() // 프로필
                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                default:
                    AttendanceView()
                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                }
            }

            // 커스텀 플로팅 탭바 (조건부 표시)
            if !hideFloatingTabBar {
                VStack {
                    Spacer()
                    CustomFloatingTabView(selectedTab: $selectedTab)
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
    }
}

#Preview {
    MainTabView()
}
