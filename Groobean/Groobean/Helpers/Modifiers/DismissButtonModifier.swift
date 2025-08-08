//
//  DismissButtonModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/7.
//

import SwiftUI

// MARK: - 커스텀 뒤로 가기 버튼을 사용하기 위한 커스텀 뷰 모디파이어
struct DismissButtonModifier: ViewModifier {
    // 이전 화면으로 돌아가기 기능
    @Environment(\.dismiss) var dismiss
    
    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .tint(Constants.Colors.tintColor)
                    }
                }
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func customBackButton() -> some View {
        self.modifier(DismissButtonModifier())
    }
}
