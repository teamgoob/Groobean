//
//  DeleteAccountView  .swift
//  Groobean
//
//  Created by 박선린 on 10/1/25.
//

import SwiftUI

struct DeleteAccountView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel = DeleteAccountViewModel()
    @State private var showConfirmAlert = false
    var body: some View {
        ZStack {
            VStack {
                if viewModel.isLoading == true {
                    Spacer()
                    ProgressView()
                    Text("사용자 정보를 모두 불러오고 있습니다..")
                    Spacer()
                } else if viewModel.isLoading == false {
                    ScrollView {
                        // MARK: TestCode - 아래 주석 내용은 그룹장인 그룹이 있을 때 뜨는 뷰로 테스트를 위해 주석처리
//                        if viewModel.isOwnerGroups.count > 0 {
//                            VStack(alignment: .leading, spacing: 16) {
//                                // 안내 타이틀
//                                VStack(alignment: .leading, spacing: 1) {
//                                    Text("그룹장 위임 안내")
//                                        .font(.title3)
//                                        .bold()
//                                    Text("그룹장인 그룹이 존재합니다. 아래 그룹의 그룹장 위임 후 진행해주세요.")
//                                        .font(.system(size: 13))
//                                        .foregroundColor(Constants.Colors.lightGrayColor)
//                                }
//                                .padding(.bottom, 8)
//                                VStack {
//                                    ForEach(viewModel.isOwnerGroups) { group in
//                                        VStack {
//                                            Text(group.name)
//                                                .font(.system(size: 15))
//                                                .frame(maxWidth: .infinity, alignment: .leading)
//                                            //                                        .padding(.horizontal)
//                                                .padding()
//                                            Divider()
//                                        }
//                                        .frame(maxWidth: .infinity, alignment: .leading)
//                                        
//                                    }
//                                }
//                                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
//                            }
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                        } else if viewModel.isOwnerGroups.count == 0 {
                            VStack(alignment: .leading, spacing: 16) {
                                
                                // 안내 타이틀
                                Text("회원 탈퇴 안내")
                                    .font(.title3)
                                    .bold()
                                    .padding(.bottom, 8)
                                
                                // 안내 문구
                                Text("""
                        회원 탈퇴 시 귀하의 개인정보(이메일, 이름, 프로필 사진 등)는 모두 삭제됩니다.
                        
                        다만 서비스의 안정성과 다른 사용자와의 기록 보존을 위해,
                        귀하가 작성한 게시물·댓글·목표·일정 등은 삭제되지 않으며 작성자는 “탈퇴회원”으로 표시됩니다.
                        """)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .lineSpacing(4)
                                
                                Divider()
                                
                                // 탈퇴 버튼
                                Button(role: .destructive) {
                                    showConfirmAlert = true
                                } label: {
                                    Text("회원 탈퇴")
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .font(.headline)
                                        .foregroundStyle(Constants.Colors.redColor)
                                        .background(Constants.Colors.redColor.opacity(0.2))
                                        .cornerRadius(Constants.CornerRadius.block)
                                }
                                .alert("정말 탈퇴하시겠습니까?", isPresented: $showConfirmAlert) {
                                    Button("탈퇴", role: .destructive) {
                                        // 실제 탈퇴 로직 실행
                                        print("계정 삭제 로직 실행")
                                        Task {
                                            await viewModel.deleteAccountAndUserDataChange()
                                        }
                                    }
                                    Button("취소", role: .cancel) { }
                                } message: {
                                    Text("탈퇴 후에는 계정을 복구할 수 없습니다.")
                                }
                            }
                            .padding()
                            
//                        }
                        
                    }
                }
                
            }
            .onAppear {
                viewModel.onAppear()
                
                // MARK: TestCode - 위에 viewModel.onAppear() 메서드를 끄고 아래 함수를 사용하면 탈퇴 안내 페에지 및 탈퇴 버튼 확인 가능
                //                viewModel.isLoading = false
            }
            .onDisappear {
                viewModel.isLoading = true
            }
            .navigationBarBackButtonHidden(true)
            .navigationBarTitle("계정 삭제")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button{
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("취소")
                        }
                        .tint(.black)
                    }
                }
            }
            .fullScreenCover(isPresented: $viewModel.identityVerificationView) {
                    VStack {
                        HStack {
                            Spacer()
                            Button {
                                dismiss()
                                viewModel.identityVerificationView.toggle()
                            } label: {
                                Image(systemName: "multiply.circle.fill")
                                    .resizable()
                                    .frame(width: 40, height: 40)
                                    .foregroundStyle(Constants.Colors.primaryColor)
                            }
                        }
                        .padding()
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
                                TextField("이메일 입력", text: $viewModel.email)
                                    .largeTextFieldStyle()
                            }
                            // 비밀번호 입력 텍스트필드
                            // LargeTextFieldModifier 적용
                            VStack(alignment: .leading) {
                                Text("Password")
                                    .padding(.horizontal, 20)
                                SecureField("비밀번호 입력", text: $viewModel.password)
                                    .largeTextFieldStyle()
                            }
                        }
                        .padding(.vertical)
                        Spacer()
                        // 로그인 버튼
                        // LargeButtonModifier 적용
                        Button {
                            viewModel.reauthenticateCurrentUser { result in
                                switch result {
                                case .success:
                                    print("✅ 비밀번호 확인 성공")
                                    viewModel.identityVerificationView = false
                                case .failure(let error):
                                    print("❌ 비밀번호 확인 실패: \(error.localizedDescription)")
                                }
                            }
                        } label: {
                            Text("본인 확인하기")
//                                .largeButtonStyle()
                                .floatingCapsuleStyle()
                                .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                    .background(Constants.Colors.backgroundColor)
                    .hideKeyboardOnTap()
            }
        }
    }
}

#Preview {
    DeleteAccountView()
}
