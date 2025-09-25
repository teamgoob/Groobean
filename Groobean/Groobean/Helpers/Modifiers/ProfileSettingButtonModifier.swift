//
//  ProfileSettingButtonModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/26.
//

import SwiftUI

// MARK: - 프로필 설정 버튼 네비게이션 아이템을 사용하기 위한 커스텀 뷰 모디파이어
struct ProfileSettingButtonModifier: ViewModifier {
    // 네비게이션 상단 우측 아이템으로 등록
    // 버튼 선택 시 ProfileSettingView()로 이동
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        ProfileSettingView()
                        // 커스텀 뒤로 가기 버튼 적용
                            .customBackButton()
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .tint(Constants.Colors.tintColor.opacity(0.5))
                    }
                }
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func profileSettingButton() -> some View {
        self.modifier(ProfileSettingButtonModifier())
    }
}
