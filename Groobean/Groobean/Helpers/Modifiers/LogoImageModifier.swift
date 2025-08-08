//
//  LogoImageModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/7.
//

import SwiftUI

// MARK: - 메인 로고 이미지에 스타일을 적용하기 위한 커스텀 뷰 모디파이어
// .resizable() 모디파이어는 별도로 적용 필요
// 입력한 margin을 이용해 이미지의 크기 결정
struct LogoImageModifier: ViewModifier {
    let margin: CGFloat
    
    func body(content: Content) -> some View {
        content
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .padding(.horizontal, margin)
            .shadow(radius: 5, y: 5)
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func logoImageStyle(margin: CGFloat = 50) -> some View {
        self.modifier(LogoImageModifier(margin: margin))
    }
}
