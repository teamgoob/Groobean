//
//  FloatingTabBarHidingModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/22.
//

import SwiftUI

// MARK: - 플로팅 탭 바 표시 여부를 설정하기 위한 커스텀 뷰 모디파이어
struct FloatingTabBarHidingModifier: ViewModifier {
    // 플로팅 탭 바 숨기기 플래그
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    let oldValue: Bool
    let newValue: Bool
    
    func body(content: Content) -> some View {
        content
            // 새로운 뷰의 플로팅 탭 바 표시 여부 결정
            .onAppear {
                hideFloatingTabBar.wrappedValue = self.newValue
            }
            // 기존 뷰로 돌아올 때 설정한 표시 여부에 따라 다시 변경
            .onDisappear {
                hideFloatingTabBar.wrappedValue = self.oldValue
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func hideFloatingTabBar(forNow oldValue: Bool, forNext newValue: Bool) -> some View {
        self.modifier(FloatingTabBarHidingModifier(oldValue: oldValue, newValue: newValue))
    }
}
