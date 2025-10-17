//
//  LoginSelectingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 로그인 / 회원 가입 선택 화면
struct LoginSelectingView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                // 콩돌이 이미지 표시
                // LogoImageModifier 적용
                Constants.Images.mainImage
                    .resizable()
                    .logoImageStyle(margin: 80)
                Spacer()
                VStack(spacing: 10){
                    // 로그인 화면 이동 버튼
                    NavigationLink {
                        LoginView()
                    } label: {
                        // LargeButtonModifier 적용
                        Text("로그인하기")
//                            .largeButtonStyle()
                            .floatingCapsuleStyle()
                            .padding(.horizontal)
                    }
                    // 회원 가입 화면 이동 버튼
                    NavigationLink {
                        SignUpView()
                    } label: {
                        Text("계정 만들기")
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(Constants.Colors.backgroundColor)
            // 네비게이션 바 색상 숨기기
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    LoginSelectingView()
}
