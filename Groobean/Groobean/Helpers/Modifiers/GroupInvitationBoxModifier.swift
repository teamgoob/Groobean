//
//  GroupInvitationBoxModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/12.
//

import SwiftUI

// MARK: - 그룹 초대 목록 네비게이션 아이템을 사용하기 위한 커스텀 뷰 모디파이어
struct GroupInvitationBoxModifier: ViewModifier {
    // 네비게이션 상단 우측 아이템으로 등록
    // 버튼 선택 시 GroupInvitationListView()로 이동
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        GroupInvitationListView()
                    } label: {
                        // 현재 사용자에게 도착한 초대가 있는 경우 배지 표시
                        if GroupManager.shared.groupInvitationList.isEmpty {
                            Image(systemName: "envelope")
                                .foregroundStyle(Constants.Colors.tintColor)
                        } else {
                            Image(systemName: "envelope.badge")
                                .foregroundStyle(Constants.Colors.redColor, Constants.Colors.tintColor)
                        }
                    }
                }
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func groupInvitationBox() -> some View {
        self.modifier(GroupInvitationBoxModifier())
    }
}
