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
            GroupSelectingMenuView {
                GroupHomeView()
            }
                .tabItem {
                    Image(systemName: "house")
                }

            // 공지 / 게시글 탭
            BoardListView()
                .tabItem {
                    Image(systemName: "clipboard")
                }
            // 출석 탭
            GroupSelectingMenuView {
                AttendanceView()
            }
                .tabItem {
                    Image(systemName: "checkmark.circle")
                }
            // 목표 탭
            GoalView() // 테스트용
                .tabItem {
                    Image(systemName: "checkmark.circle")
                }
            // 일정 탭
            ScheduleListView()
                .tabItem {
                    Image(systemName: "calendar.badge.clock")
                }
            // 프로필 / 설정 탭
            ProfileSettingView()
                .tabItem {
                    Image(systemName: "person.crop.circle")
                }
        }
        .task {
            // 사용자가 속한 그룹이 있지만, 선택한 그룹이 없는 경우 그룹 목록의 첫 번째 그룹을 선택
            await GroupManager.shared.selectFirstGroupForCurrentGroup()
            // 현재 선택한 그룹의 정보를 불러오기
            await GroupManager.shared.loadCurrentGroupData()
        }
    }
}

#Preview {
    MainTabView()
}
