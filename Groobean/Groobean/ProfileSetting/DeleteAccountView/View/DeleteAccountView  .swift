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
                        //=============================================
                        if viewModel.isOwnerGroups.count > 0 {
                            DeleteAccountRestrictedView(isOwnerGroups: $viewModel.isOwnerGroups)
                        //=============================================
                        } else if viewModel.isOwnerGroups.count == 0 {
                            DeleteAccountInfo(identityVerificationView: $viewModel.isIdentityVerificationView, showConfirmAlert: $showConfirmAlert) {
                                Task {
                                    await viewModel.deleteAccountAndUserDataChange()
                                }
                            }
                            
                        }
                        
                    }
                }
                
            }
            .onAppear {
                viewModel.onAppear()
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
            .fullScreenCover(isPresented: $viewModel.isIdentityVerificationView) {
                IdentityVerificationView(isIdentityVerificationView: $viewModel.isIdentityVerificationView,
                                         showConfirmAlert: $showConfirmAlert, email: $viewModel.email, password: $viewModel.password) {
                    viewModel.reauthenticateCurrentUser { result in
                        switch result {
                        case .success:
                            print("✅ 비밀번호 확인 성공")
                            viewModel.isIdentityVerificationView = false
                            showConfirmAlert = true
                        case .failure(let error):
                            print("❌ 비밀번호 확인 실패: \(error.localizedDescription)")
                        }
                        
                    }
                }
            }
        }
        .hideFloatingTabBarStacked()
    }
}

#Preview {
    DeleteAccountView()
}
