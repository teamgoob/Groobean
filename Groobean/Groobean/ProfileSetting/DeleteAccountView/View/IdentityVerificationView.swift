//
//  IdentityVerificationView.swift
//  Groobean
//
//  Created by 박선린 on 10/6/25.
//

import SwiftUI
// 본인 인증 뷰
struct IdentityVerificationView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var isIdentityVerificationView: Bool
    @Binding var showConfirmAlert: Bool
    @Binding var email: String
    @Binding var password: String
    let reauthenticateCurrentUser: () -> Void
    var body: some View {
        VStack {
            HStack {
                
                Spacer()
                Button {
                    isIdentityVerificationView.toggle()
                } label: {
                    Image(systemName: "multiply.circle.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundStyle(Constants.Colors.primaryColor)
                }
                .padding(.trailing)
            }
//            .padding()
            HStack {
                VStack(alignment: .center, spacing: 5) {
                    Text("본인인증")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.black)
                    Text("회원 탈퇴를 위한 본인인증을 진행해주세요.")
                        .foregroundStyle(.gray)
                        .font(.caption2)
                }
            }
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
                    Text("Email")
                        .padding(.horizontal, 20)
                    TextField("이메일 입력", text: $email)
                        .largeTextFieldStyle()
                }
                // 비밀번호 입력 텍스트필드
                // LargeTextFieldModifier 적용
                VStack(alignment: .leading) {
                    Text("Password")
                        .padding(.horizontal, 20)
                    SecureField("비밀번호 입력", text: $password)
                        .largeTextFieldStyle()
                }
            }
            .padding(.vertical)
            Spacer()
            // 로그인 버튼
            // LargeButtonModifier 적용
            Button {
                reauthenticateCurrentUser()
            } label: {
                Text("본인 확인하기")
//                    .largeButtonStyle()
                    .floatingCapsuleStyle()
                    .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(Constants.Colors.backgroundColor)
        .hideKeyboardOnTap()
    }
}

#Preview {
//    IdentityVerificationView()
}
