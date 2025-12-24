//
//  SignUpView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 회원 가입 화면
struct SignUpView: View {
    // 이전 화면으로 돌아가기 기능
    @Environment(\.dismiss) var dismiss
    @Environment(\.navigationPath) var path
    @State var signUpViewModel = SignUpViewModel()
    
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
                    
                    // 이메일, 비밀번호, 이름 입력 필드
                    VStack(spacing: 20) {
                        // 이메일 입력 텍스트필드
                        // LargeTextFieldModifier 적용
                        VStack(alignment: .leading) {
                            HStack {
                                Text("이메일")
                                    .foregroundStyle(Constants.Colors.textColor)
                                    .padding(.leading, 20)
                                // 이메일 중복 검사 버튼
                                Button {
                                    // 이메일 중복 검사 수행
                                    Task { await signUpViewModel.checkEmailAvailability()
                                    }
                                } label: {
                                    Text("중복 확인")
                                        .foregroundStyle(Constants.Colors.textColor)
                                        .font(.caption)
                                        .padding(4)
                                        .background(Constants.Colors.primaryColor)
                                        .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton)
                                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                                }
                                // 이메일 중복 검사 결과 이미지
                                Image(systemName: signUpViewModel.emailAvailable ? "checkmark.seal.fill" : "xmark.seal.fill")
                                    .resizable()
                                    .foregroundStyle(signUpViewModel.emailAvailable ? Constants.Colors.primaryColor : Constants.Colors.redColor)
                                    .frame(width: 20, height: 20)
                            }
                            TextField("이메일 입력", text: $signUpViewModel.email)
                                .largeTextFieldStyle()
                            // 이메일 글자 수가 설정한 제한을 넘지 않도록 구현
                            // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                                .onChange(of: signUpViewModel.email) { oldValue, newValue in
                                    // 입력한 이메일 변경 시 중복 검사 결과를 false로 설정
                                    signUpViewModel.emailAvailable = false
                                    if newValue.count > signUpViewModel.emailLengthLimit {
                                        signUpViewModel.email = String(newValue.prefix(signUpViewModel.emailLengthLimit))
                                    }
                                }
                        }
                        // 비밀번호 입력 텍스트필드
                        // LargeTextFieldModifier 적용
                        VStack(alignment: .leading) {
                            Text("비밀번호")
                                .foregroundStyle(Constants.Colors.textColor)
                                .padding(.horizontal, 20)
                            ZStack(alignment: .trailing) {
                                // 비밀번호 표시 여부에 따라 SecureField 혹은 TextField 표시
                                if signUpViewModel.isSecure {
                                    SecureField("비밀번호 입력 (8 ~ 20자)", text: $signUpViewModel.password)
                                        .padding(.vertical, 1)
                                        .largeTextFieldStyle()
                                    // 비밀번호 글자 수가 설정한 제한을 넘지 않도록 구현
                                    // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                                        .onChange(of: signUpViewModel.password) { oldValue, newValue in
                                            if newValue.count > signUpViewModel.passwordLengthLimit {
                                                signUpViewModel.password = String(newValue.prefix(signUpViewModel.passwordLengthLimit))
                                            }
                                        }
                                } else {
                                    TextField("비밀번호 입력 (8 ~ 20자)", text: $signUpViewModel.password)
                                        .largeTextFieldStyle()
                                    // 비밀번호 글자 수가 설정한 제한을 넘지 않도록 구현
                                    // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                                        .onChange(of: signUpViewModel.password) { oldValue, newValue in
                                            if newValue.count > signUpViewModel.passwordLengthLimit {
                                                signUpViewModel.password = String(newValue.prefix(signUpViewModel.passwordLengthLimit))
                                            }
                                        }
                                }
                                
                                // 비밀번호 표시 여부 변경 버튼
                                Button {
                                    signUpViewModel.isSecure.toggle()
                                } label: {
                                    Image(systemName: signUpViewModel.isSecure ? "eye.slash.fill" : "eye.fill")
                                        .foregroundStyle(Constants.Colors.lightGrayColor)
                                }
                                .padding(.trailing, 26)
                                
                            }
                        }
                        // 이름 입력 텍스트 필드
                        // LargeTextFieldModifier 적용
                        VStack(alignment: .leading) {
                            Text("이름")
                                .foregroundStyle(Constants.Colors.textColor)
                                .padding(.horizontal, 20)
                            TextField("이름 입력 (최대 10글자)", text: $signUpViewModel.name)
                                .largeTextFieldStyle()
                            // 이름 글자 수가 설정한 제한을 넘지 않도록 구현
                            // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                                .onChange(of: signUpViewModel.name) { oldValue, newValue in
                                    if newValue.count > signUpViewModel.nameLengthLimit {
                                        signUpViewModel.name = String(newValue.prefix(signUpViewModel.nameLengthLimit))
                                    }
                                }
                        }
                    }
                    .padding(.vertical)
                    Spacer()
                }
            }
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
            .alert("입력하신 이메일로 인증 메일을 전송했습니다.\n 확인 후 로그인해주세요.", isPresented: $signUpViewModel.showVerificationSendedAlert) {
                Button("확인", role: .cancel) {
                    // 입력한 정보 삭제
                    signUpViewModel.clearSignUpInfo()
                    // 처음 화면으로 돌아가기
                    path.wrappedValue = NavigationPath()
                }
            } message: {
                Text("스팸 메일함도 확인해주세요.")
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
        // 뒤로 가기 전, 입력한 정보 삭제
        .customBackButton(do: signUpViewModel.clearSignUpInfo)
        // 화면 빈 공간 터치 시 입력 키보드 내리기
        .hideKeyboardOnTap()
        // 토스트 메세지 기능 추가
        .toastMessage(isPresented: $signUpViewModel.showToast, message: $signUpViewModel.toastMessageString)
    }
}

#Preview {
    SignUpView()
}
