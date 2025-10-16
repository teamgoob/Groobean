//
//  SignUpView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 회원 가입 화면
struct SignUpView: View {
    @State var signUpViewModel = SignUpViewModel()
    
    var body: some View {
        ScrollView {
            VStack {
                Spacer()
                // 콩돌이 이미지
                // LogoImageModifier 적용
                Constants.Images.mainImage
                    .resizable()
                    .logoImageStyle(margin: 100)
                
                // 이메일, 비밀번호, 이름 입력 필드
                VStack(spacing: 20) {
                    // 이메일 입력 텍스트필드
                    // LargeTextFieldModifier 적용
                    VStack(alignment: .leading) {
                        Text("Email")
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding(.horizontal, 20)
                        TextField("이메일 입력", text: $signUpViewModel.email)
                            .largeTextFieldStyle()
                    }
                    // 비밀번호 입력 텍스트필드
                    // LargeTextFieldModifier 적용
                    VStack(alignment: .leading) {
                        Text("Password")
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding(.horizontal, 20)
                        SecureField("비밀번호 입력", text: $signUpViewModel.password)
                            .largeTextFieldStyle()
                    }
                    // 이름 입력 텍스트 필드
                    // LargeTextFieldModifier 적용
                    VStack(alignment: .leading) {
                        Text("Name")
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding(.horizontal, 20)
                        TextField("이름 입력", text: $signUpViewModel.name)
                            .largeTextFieldStyle()
                    }
                }
                .padding(.vertical)
                Spacer()
                // 회원 가입 버튼
                // LargeButtonModifier 적용
                Button {
                    // 회원 가입 메서드 호출
                    Task {
                        await signUpViewModel.createUser()
                    }
                } label: {
                    Text("회원 가입")
//                        .largeButtonStyle()
                        .floatingCapsuleStyle()
                        .padding(.horizontal)
                }
            }
        }
        .padding(.vertical)
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 뷰 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("회원 가입")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // 커스텀 돌아가기 버튼 적용
        // DismissButtonModifier 적용
        .customBackButton()
        // 화면 빈 공간 터치 시 입력 키보드 내리기
        .hideKeyboardOnTap()
    }
}

#Preview {
    SignUpView()
}
