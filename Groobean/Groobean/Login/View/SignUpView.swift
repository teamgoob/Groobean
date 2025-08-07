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
    @State var signUpViewModel = SignUpViewModel()
    
    var body: some View {
        VStack {
            Spacer()
            // 콩돌이 이미지
            Constants.Images.mainImage
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 100)
                .shadow(radius: 5, y: 5)
            
            // 이메일, 비밀번호, 이름 입력 필드
            VStack(spacing: 20) {
                // 이메일 입력 텍스트필드
                VStack(alignment: .leading) {
                    Text("Email")
                        .padding(.horizontal, 20)
                    TextField("이메일 입력", text: $signUpViewModel.email)
                        .textInputAutocapitalization(.never)
                        .padding()
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .padding(.horizontal)
                }
                // 비밀번호 입력 텍스트필드
                VStack(alignment: .leading) {
                    Text("Password")
                        .padding(.horizontal, 20)
                    SecureField("비밀번호 입력", text: $signUpViewModel.password)
                        .textInputAutocapitalization(.never)
                        .padding()
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .padding(.horizontal)
                }
                // 이름 입력 텍스트 필드
                VStack(alignment: .leading) {
                    Text("Name")
                        .padding(.horizontal, 20)
                    TextField("이름 입력", text: $signUpViewModel.name)
                        .textInputAutocapitalization(.never)
                        .padding()
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
            Spacer()
            // 회원 가입 버튼
            Button {
                // 회원 가입 메서드 호출
                Task {
                    await signUpViewModel.createUser()
                }
            } label: {
                Text("회원 가입")
                    .foregroundStyle(Constants.Colors.textColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Constants.Colors.primaryColor)
                    .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
                    .padding(.horizontal)
            }
        }
        .padding(.vertical)
        // 커스텀 돌아가기 버튼 적용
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

#Preview {
    SignUpView()
}
