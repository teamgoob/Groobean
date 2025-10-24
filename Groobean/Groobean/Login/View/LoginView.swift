//
//  LoginView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 로그인 화면
struct LoginView: View {
    @State var loginViewModel = LoginViewModel()
    
    var body: some View {
        VStack {
            ScrollView {
                VStack {
                    Spacer()
                    // 콩돌이 이미지
                    // LogoImageModifier 적용
                    Constants.Images.mainImage
                        .resizable()
                        .logoImageStyle(margin: 100)
                    
                    // 이메일, 비밀번호 입력 필드
                    VStack(spacing: 20) {
                        // 이메일 입력 텍스트필드
                        // LargeTextFieldModifier 적용
                        VStack(alignment: .leading) {
                            Text("이메일")
                                .foregroundStyle(Constants.Colors.textColor)
                                .padding(.horizontal, 20)
                            TextField("이메일 입력", text: $loginViewModel.email)
                                .largeTextFieldStyle()
                        }
                        // 비밀번호 입력 텍스트필드
                        // LargeTextFieldModifier 적용
                        VStack(alignment: .leading) {
                            Text("비밀번호")
                                .foregroundStyle(Constants.Colors.textColor)
                                .padding(.horizontal, 20)
                            ZStack(alignment: .trailing) {
                                // 비밀번호 표시 여부에 따라 SecureField 혹은 TextField 표시
                                if loginViewModel.isSecure {
                                    SecureField("비밀번호 입력", text: $loginViewModel.password)
                                        .padding(.vertical, 1)
                                        .largeTextFieldStyle()
                                } else {
                                    TextField("비밀번호 입력", text: $loginViewModel.password)
                                        .largeTextFieldStyle()
                                }
                                
                                // 비밀번호 표시 여부 변경 버튼
                                Button {
                                    loginViewModel.isSecure.toggle()
                                } label: {
                                    Image(systemName: loginViewModel.isSecure ? "eye.slash.fill" : "eye.fill")
                                        .foregroundStyle(Constants.Colors.lightGrayColor)
                                }
                                .padding(.trailing, 26)
                            }
                        }
                    }
                    .padding(.vertical)
                    Spacer()
                }
            }
            // 로그인 버튼
            // LargeButtonModifier 적용
            Button {
                // 로그인 메서드 호출
                Task {
                    await loginViewModel.signIn()
                }
            } label: {
                Text("로그인")
                //                        .largeButtonStyle()
                    .floatingCapsuleStyle()
                    .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 뷰 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("로그인")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // 커스텀 돌아가기 버튼 적용
        // DismissButtonModifier 적용
        // 뒤로 가기 전, 입력한 정보 삭제
        .customBackButton(do: loginViewModel.clearLoginInfo)
        // 화면 빈 공간 터치 시 입력 키보드 내리기
        .hideKeyboardOnTap()
        // 토스트 메세지 기능 추가
        .toastMessage(isPresented: $loginViewModel.showToast, message: $loginViewModel.toastMessageString)
    }
}

#Preview {
    LoginView()
}
