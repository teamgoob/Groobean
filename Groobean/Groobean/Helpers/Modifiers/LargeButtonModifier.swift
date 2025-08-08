//
//  LargeButtonModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/7.
//

import SwiftUI

// MARK: - 긴 버튼에 스타일을 적용하기 위한 커스텀 뷰 모디파이어
struct LargeButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(Constants.Colors.textColor)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Constants.Colors.primaryColor)
            .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
            .padding(.horizontal)
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func largeButtonStyle() -> some View {
        self.modifier(LargeButtonModifier())
    }
}
