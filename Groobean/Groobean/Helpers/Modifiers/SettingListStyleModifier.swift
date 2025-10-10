//
//  SettingListStyleModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/2.
//

import SwiftUI

// MARK: - 설정 목록을 커스터마이징하기 위한 커스텀 뷰 모디파이어
struct SettingListStyleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color(UIColor.systemGray5))
            .cornerRadius(10)
            .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5),style: StrokeStyle(lineWidth: 1)))
            .padding(.horizontal)
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func settingListStyle() -> some View {
        self.modifier(SettingListStyleModifier())
    }
}
