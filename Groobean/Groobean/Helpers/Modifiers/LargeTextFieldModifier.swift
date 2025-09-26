//
//  LargeTextFieldModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/7.
//

import SwiftUI

// MARK: - 긴 텍스트필드에 스타일을 적용하기 위한 커스텀 뷰 모디파이어
struct LargeTextFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .textInputAutocapitalization(.never)
            .padding(12)
            .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
            .padding(.horizontal)
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func largeTextFieldStyle() -> some View {
        self.modifier(LargeTextFieldModifier())
    }
}
