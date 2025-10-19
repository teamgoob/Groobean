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
//    @State private var hideFloatingTabBar = false
    @StateObject private var tabBarStore = TabBarVisibilityStore()
    @StateObject private var listVM = ScheduleListViewModel()


    var body: some View {
        ZStack {
            // 현재 선택된 탭의 뷰 표시
            Group {
                switch selectedTab {
                case 0:
                    GroupSelectingMenuView {
                        AttendanceView()  // 출석
                    }
//                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                case 1:
                    GroupSelectingMenuView {
                        BoardListView()   // 게시판
                    }
//                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                case 2:
                    GroupSelectingMenuView {
                        GoalView()        // 목표
//                            .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                    }
                case 3:
                    GroupSelectingMenuView {
                        ScheduleListView() // 일정
                            .environmentObject(listVM)
                        //                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                    }
                case 4:
                    GroupSelectingMenuView {
                        ProfileSettingView() // 프로필
                    }
//                    .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                default:
                    AttendanceView()
//                        .environment(\.hideFloatingTabBar, $hideFloatingTabBar)
                }
            }

//            // 커스텀 플로팅 탭바 (조건부 표시)
//            if !hideFloatingTabBar {
//                VStack {
//                    Spacer()
//                    CustomFloatingTabView(selectedTab: $selectedTab)
//                }
//                .ignoresSafeArea(.keyboard, edges: .bottom)
//            }
            
            
            // 커스텀 플로팅 탭바 (조건부 표시)
            if !tabBarStore.isHidden {     // isHidden 사용
                VStack {
                    Spacer()
                    CustomFloatingTabView(selectedTab: $selectedTab)
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
            
            
        }
        .task {
            // 사용자가 속한 그룹이 있지만, 선택한 그룹이 없는 경우 그룹 목록의 첫 번째 그룹을 선택
            await GroupManager.shared.selectFirstGroupForCurrentGroup()
            // 현재 선택한 그룹의 정보를 불러오기
            await GroupManager.shared.loadCurrentGroupData()

            // 푸시 알림 등록 및 설정 로드 (메인 화면 진입 시)
            await PushNotificationService.shared.registerForPushNotifications()
            await NotificationManager().loadSettingsFromServer()
        }
        
        // ✅ 메인 한 곳에서만 공통 환경 주입
        .environment(\.hideFloatingTabBar, $tabBarStore.isHidden)
        .environment(\.hideFloatingTabBarDepth, $tabBarStore.depth)
        
        
    }
}

#Preview {
    MainTabView()
}
