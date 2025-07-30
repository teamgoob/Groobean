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
                Constants.Images.mainImage
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 80)
                    .shadow(radius: 5, y: 5)
                Spacer()
                VStack(spacing: 10){
                    // 로그인 화면 이동 버튼
                    NavigationLink {
                        LoginView()
                    } label: {
                        Text("로그인하기")
                            .foregroundStyle(Constants.Colors.textColor)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Constants.Colors.primaryColor)
                            .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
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
        }
    }
}

#Preview {
    LoginSelectingView()
}
