//
//  LoginCheckingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 로그인 상태 확인 화면
struct LoginCheckingView: View {
    var body: some View {
        // 콩돌이 이미지 표시
        // LogoImageModifier 적용
        Constants.Images.mainImage
            .resizable()
            .logoImageStyle(margin: 64)
            .background(Constants.Colors.backgroundColor)
            // 네비게이션 바 색상 숨기기
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarBackground(.hidden)
    }
}

#Preview {
    LoginCheckingView()
}
