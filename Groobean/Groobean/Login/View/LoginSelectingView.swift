//
//  LoginSelectingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 로그인 / 회원 가입 선택 화면
struct LoginSelectingView: View {
    // 네비게이션 경로 생성
    @State private var path = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $path) {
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
                    Button {
                        path.append("eula")
                    } label: {
                        Text("계정 만들기")
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            // 네비게이션 스택 내에서 이동할 수 있는 다음 화면 등록
            .navigationDestination(for: String.self) { value in
                if value == "eula" {
                    EULAView()
                        .environment(\.navigationPath, $path)
                }
                else if value == "signup" {
                    SignUpView()
                        .environment(\.navigationPath, $path)
                }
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
